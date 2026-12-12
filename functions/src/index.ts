import {setGlobalOptions} from "firebase-functions/v2";
import {onRequest} from "firebase-functions/v2/https";
import * as logger from "firebase-functions/logger";
import * as admin from "firebase-admin";
import {GoogleAuth} from "google-auth-library";
import axios, {isAxiosError} from "axios";

admin.initializeApp();
const db = admin.firestore();

setGlobalOptions({maxInstances: 10});

const RECENT_AUTH_MAX_AGE_SECONDS = 5 * 60;
const ACCOUNT_DELETIONS_COLLECTION = "account_deletions";
const ACCOUNT_DELETING_ERROR = "ACCOUNT_DELETING";
const MEMO_CONFLICT_ERROR = "MEMO_CONFLICT";
const NOT_FOUND_ERROR = "NOT_FOUND";

/**
 * Returns the deletion-state document reference outside users/{uid}.
 * @param {string} uid Firebase Auth UID
 * @return {admin.firestore.DocumentReference} Deletion state doc reference
 */
function getAccountDeletionRef(
  uid: string
): admin.firestore.DocumentReference {
  return db.collection(ACCOUNT_DELETIONS_COLLECTION).doc(uid);
}

/**
 * Express request helper to extract and verify Firebase ID token.
 * @param {object} req Express request with authorization header
 * @param {boolean} checkRevoked Whether to verify token revocation status
 * @return {Promise<admin.auth.DecodedIdToken | null>} Decoded token or null
 */
async function getDecodedTokenFromRequest(
  req: { headers: { authorization?: string } },
  checkRevoked = false
): Promise<admin.auth.DecodedIdToken | null> {
  const authHeader = req.headers.authorization;
  if (!authHeader || !authHeader.startsWith("Bearer ")) {
    return null;
  }
  const idToken = authHeader.split("Bearer ")[1];
  try {
    return await admin.auth().verifyIdToken(idToken, checkRevoked);
  } catch (error) {
    logger.error("Token verification failed: ", error);
    return null;
  }
}

/**
 * Express request helper to extract and verify ID token.
 * @param {object} req Express request with authorization header
 * @return {Promise<string | null>} Verified UID or null
 */
async function getUidFromRequest(
  req: { headers: { authorization?: string } }
): Promise<string | null> {
  const decodedToken = await getDecodedTokenFromRequest(req);
  return decodedToken ? decodedToken.uid : null;
}

/**
 * Checks whether auth_time is within the recent authentication window (5 min).
 * @param {unknown} authTimeSeconds Unix timestamp (seconds) from ID token
 * @param {number} nowSeconds Current server Unix timestamp (seconds)
 * @return {boolean} True when auth_time satisfies recent-auth criteria
 */
function isRecentlyAuthenticated(
  authTimeSeconds: unknown,
  nowSeconds: number = Math.floor(Date.now() / 1000)
): boolean {
  if (
    typeof authTimeSeconds !== "number" ||
    !Number.isFinite(authTimeSeconds) ||
    authTimeSeconds <= 0
  ) {
    return false;
  }
  return nowSeconds - authTimeSeconds <= RECENT_AUTH_MAX_AGE_SECONDS;
}

/**
 * Helper to check if the request is made by an admin.
 * @param {object} req Express request with authorization header
 * @return {Promise<boolean>} True if the user has admin claims
 */
async function isAdminRequest(
  req: { headers: { authorization?: string } }
): Promise<boolean> {
  const authHeader = req.headers.authorization;
  if (!authHeader || !authHeader.startsWith("Bearer ")) {
    return false;
  }
  const idToken = authHeader.split("Bearer ")[1];
  try {
    const decodedToken = await admin.auth().verifyIdToken(idToken);
    return decodedToken.admin === true;
  } catch (error) {
    return false;
  }
}

/**
 * Helper to fetch a Google IAM / ADC access token with a timeout.
 * @param {GoogleAuth} auth GoogleAuth instance
 * @param {number} timeoutMs Timeout in milliseconds
 * @return {Promise<string | null | undefined>} Access token string
 */
async function getAccessTokenWithTimeout(
  auth: GoogleAuth,
  timeoutMs: number
): Promise<string | null | undefined> {
  let timerId: NodeJS.Timeout | undefined;
  const timeoutPromise = new Promise<never>((_, reject) => {
    timerId = setTimeout(() => {
      reject(new Error("Authentication timed out"));
    }, Math.max(0, timeoutMs));
  });

  const authPromise = (async () => {
    const client = await auth.getClient();
    const tokenResponse = await client.getAccessToken();
    return tokenResponse.token;
  })();

  try {
    return await Promise.race([authPromise, timeoutPromise]);
  } finally {
    if (timerId) {
      clearTimeout(timerId);
    }
  }
}

/**
 * Memos API endpoint.
 * @param {object} req Express request object
 * @param {object} res Express response object
 * @return {Promise<void>}
 */
export const memos = onRequest(async (req, res) => {
  const uid = await getUidFromRequest(req);
  if (!uid) {
    res.status(401).send("Unauthorized");
    return;
  }

  const pathParts = req.path.split("/").filter((p) => p !== "");
  const memoId = pathParts.length > 0 ? pathParts[0] : null;

  const userMemosRef = db.collection("users").doc(uid).collection("memos");
  const deletionStateRef = getAccountDeletionRef(uid);

  try {
    if (req.method === "GET") {
      if (memoId) {
        const doc = await userMemosRef.doc(memoId).get();
        if (!doc.exists) {
          res.status(404).send("Not Found");
          return;
        }
        res.status(200).json({id: doc.id, ...doc.data()});
      } else {
        const snapshot = await userMemosRef.orderBy("createdAt", "desc").get();
        const list = snapshot.docs.map((doc) => ({id: doc.id, ...doc.data()}));
        res.status(200).json(list);
      }
    } else if (req.method === "POST") {
      const {title, content, isDeleted} = req.body;
      if (typeof title !== "string" || typeof content !== "string") {
        res.status(400).send("Bad Request: title and content must be strings");
        return;
      }
      if (isDeleted !== undefined && typeof isDeleted !== "boolean") {
        res.status(400).send("Bad Request: isDeleted must be a boolean");
        return;
      }
      const now = new Date().toISOString();
      const memoData = {
        title,
        content: content || "",
        createdAt: now,
        updatedAt: now,
        isDeleted: isDeleted ?? false,
      };

      const id = req.body.id;
      if (id && typeof id !== "string") {
        res.status(400).send("Bad Request: id must be a string");
        return;
      }

      const docRef = id ? userMemosRef.doc(id) : userMemosRef.doc();
      try {
        await db.runTransaction(async (tx) => {
          const deletionSnap = await tx.get(deletionStateRef);
          if (deletionSnap.exists) {
            throw new Error(ACCOUNT_DELETING_ERROR);
          }
          if (id) {
            const existingMemo = await tx.get(docRef);
            if (existingMemo.exists) {
              throw new Error(MEMO_CONFLICT_ERROR);
            }
          }
          tx.create(docRef, memoData);
        });
        res.status(201).json({id: docRef.id, ...memoData});
      } catch (error) {
        const err = error as { code?: number; message?: string };
        if (err.message === ACCOUNT_DELETING_ERROR) {
          res.status(409).send("Conflict: Account deletion in progress");
          return;
        }
        if (err.message === MEMO_CONFLICT_ERROR || err.code === 6) {
          res.status(409).send("Conflict: Memo with this ID already exists");
          return;
        }
        throw error;
      }
    } else if (req.method === "PUT") {
      if (!memoId) {
        res.status(400).send("ID is required");
        return;
      }
      const {title, content, isDeleted} = req.body;
      if (typeof title !== "string" || typeof content !== "string") {
        res.status(400).send("Bad Request: title and content must be strings");
        return;
      }
      if (isDeleted !== undefined && typeof isDeleted !== "boolean") {
        res.status(400).send("Bad Request: isDeleted must be a boolean");
        return;
      }
      const now = new Date().toISOString();

      const docRef = userMemosRef.doc(memoId);
      try {
        const responseMemo = await db.runTransaction(async (tx) => {
          const deletionSnap = await tx.get(deletionStateRef);
          if (deletionSnap.exists) {
            throw new Error(ACCOUNT_DELETING_ERROR);
          }
          const doc = await tx.get(docRef);
          if (!doc.exists) {
            throw new Error(NOT_FOUND_ERROR);
          }

          const existingData = doc.data() ?? {};
          const resolvedCreatedAt =
            typeof existingData.createdAt === "string" ?
              existingData.createdAt :
              now;
          const resolvedIsDeleted =
            isDeleted !== undefined ?
              isDeleted :
              Boolean(existingData.isDeleted);
          const updateData: Record<string, unknown> = {
            title,
            content: content || "",
            updatedAt: now,
          };
          if (isDeleted !== undefined) {
            updateData.isDeleted = isDeleted;
          }

          tx.update(docRef, updateData);
          return {
            id: memoId,
            title,
            content: content || "",
            createdAt: resolvedCreatedAt,
            updatedAt: now,
            isDeleted: resolvedIsDeleted,
          };
        });
        res.status(200).json(responseMemo);
      } catch (error) {
        const err = error as { message?: string };
        if (err.message === ACCOUNT_DELETING_ERROR) {
          res.status(409).send("Conflict: Account deletion in progress");
          return;
        }
        if (err.message === NOT_FOUND_ERROR) {
          res.status(404).send("Not Found");
          return;
        }
        throw error;
      }
    } else {
      res.status(405).send("Method Not Allowed");
    }
  } catch (error) {
    logger.error("Error handling memos API: ", error);
    res.status(500).send("Internal Server Error");
  }
});

/**
 * Validates and parses a positive integer query parameter.
 * @param {unknown} rawValue Raw query value
 * @param {number} defaultValue Fallback when undefined
 * @param {number} maxValue Maximum allowed integer value
 * @return {number | null} Parsed integer or null when invalid
 */
function parsePositiveIntQuery(
  rawValue: unknown,
  defaultValue: number,
  maxValue: number = Number.MAX_SAFE_INTEGER
): number | null {
  if (rawValue === undefined) {
    return defaultValue;
  }
  if (typeof rawValue !== "string" || !/^\d+$/.test(rawValue.trim())) {
    return null;
  }
  const parsed = Number.parseInt(rawValue.trim(), 10);
  if (!Number.isSafeInteger(parsed) || parsed < 1 || parsed > maxValue) {
    return null;
  }
  return parsed;
}

/**
 * Users API endpoint.
 * @param {object} req Express request object
 * @param {object} res Express response object
 * @return {Promise<void>}
 */
export const users = onRequest(async (req, res) => {
  const decodedToken = await getDecodedTokenFromRequest(req);
  if (!decodedToken) {
    res.status(401).send("Unauthorized");
    return;
  }
  const uid = decodedToken.uid;

  const pathParts = req.path.split("/").filter((p) => p !== "");
  const firstPath = pathParts.length > 0 ? pathParts[0] : null;

  try {
    if (firstPath === "me") {
      const docRef = db.collection("users").doc(uid);
      const deletionStateRef = getAccountDeletionRef(uid);

      if (req.method === "GET") {
        const [deletionSnap, doc] = await Promise.all([
          deletionStateRef.get(),
          docRef.get(),
        ]);
        if (deletionSnap.exists) {
          res.status(404).send("Not Found");
          return;
        }
        if (!doc.exists) {
          const userRecord = await admin.auth().getUser(uid);
          const initialProfile = {
            name: userRecord.displayName || "テストユーザー",
            email: userRecord.email || "",
            displayName: userRecord.displayName || "テスト",
            phone: userRecord.phoneNumber || "",
            avatarUrl: userRecord.photoURL || "",
          };
          try {
            const resolvedProfile = await db.runTransaction(async (tx) => {
              const txDeletionSnap = await tx.get(deletionStateRef);
              if (txDeletionSnap.exists) {
                throw new Error(ACCOUNT_DELETING_ERROR);
              }
              const existingDoc = await tx.get(docRef);
              if (existingDoc.exists) {
                return existingDoc.data();
              }
              tx.set(docRef, initialProfile);
              return initialProfile;
            });
            res.status(200).json(resolvedProfile);
          } catch (error) {
            const err = error as { message?: string };
            if (err.message === ACCOUNT_DELETING_ERROR) {
              res.status(404).send("Not Found");
              return;
            }
            throw error;
          }
        } else {
          res.status(200).json(doc.data());
        }
      } else if (req.method === "PUT") {
        const {name, displayName, phone, email, avatarUrl} = req.body;
        if (
          (name !== undefined && typeof name !== "string") ||
          (displayName !== undefined && typeof displayName !== "string") ||
          (phone !== undefined && typeof phone !== "string") ||
          (email !== undefined && typeof email !== "string") ||
          (avatarUrl !== undefined && typeof avatarUrl !== "string")
        ) {
          res.status(400).send("Bad Request: Profile fields must be strings");
          return;
        }

        const updateData: Record<string, string> = {};
        if (name !== undefined) {
          updateData.name = name;
        }
        if (displayName !== undefined) {
          updateData.displayName = displayName;
        }
        if (phone !== undefined) {
          updateData.phone = phone;
        }
        if (email !== undefined) {
          updateData.email = email;
        }
        if (avatarUrl !== undefined) {
          updateData.avatarUrl = avatarUrl;
        }

        try {
          const responseProfile = await db.runTransaction(async (tx) => {
            const deletionSnap = await tx.get(deletionStateRef);
            if (deletionSnap.exists) {
              throw new Error(ACCOUNT_DELETING_ERROR);
            }
            const existingDoc = await tx.get(docRef);
            tx.set(docRef, updateData, {merge: true});
            const savedData: Record<string, unknown> = {
              ...(existingDoc.data() || {}),
              ...updateData,
            };
            return {
              name: (savedData.name as string) || "",
              displayName: (savedData.displayName as string) || "",
              phone: (savedData.phone as string) || "",
              email: (savedData.email as string) || "",
              avatarUrl: (savedData.avatarUrl as string) || "",
            };
          });
          res.status(200).json(responseProfile);
        } catch (error) {
          const err = error as { message?: string };
          if (err.message === ACCOUNT_DELETING_ERROR) {
            res.status(409).send("Conflict: Account deletion in progress");
            return;
          }
          throw error;
        }
      } else if (req.method === "DELETE") {
        // 失効・無効化済みトークンを拒否するため、失効確認付きで再検証する
        const verifiedToken = await getDecodedTokenFromRequest(req, true);
        if (!verifiedToken || verifiedToken.uid !== uid) {
          res.status(401).send("Unauthorized");
          return;
        }
        // 破壊的削除の開始前に ID トークンの auth_time（5分以内）をサーバー側でも検証
        if (!isRecentlyAuthenticated(verifiedToken.auth_time)) {
          res.status(403).json({
            code: "requires-recent-login",
            error: "Forbidden: Recent authentication required",
          });
          return;
        }
        // 削除対象ツリー外に退会状態を記録し、並行する書き込みを拒否（再試行は許可）
        await deletionStateRef.set(
          {
            status: "deleting",
            updatedAt: admin.firestore.FieldValue.serverTimestamp(),
          },
          {merge: true}
        );
        // ユーザードキュメント配下（memosサブコレクション等）を一括削除
        await db.recursiveDelete(docRef);
        // レート制限ドキュメントが存在する場合は併せて削除
        const rateLimitDocRef = db
          .collection("rate_limits")
          .doc(`routes_${uid}`);
        await rateLimitDocRef.delete();
        await deletionStateRef.set(
          {
            status: "deleted",
            updatedAt: admin.firestore.FieldValue.serverTimestamp(),
          },
          {merge: true}
        );
        res.status(200).json({message: "Account data deleted"});
      } else {
        res.status(405).send("Method Not Allowed");
      }
      return;
    }

    if (
      req.method === "POST" ||
      req.method === "PUT" ||
      req.method === "PATCH" ||
      req.method === "DELETE"
    ) {
      const isAdmin = await isAdminRequest(req);
      if (!isAdmin) {
        res.status(403).send("Forbidden: Admin privilege required");
        return;
      }
    }

    if (req.method === "GET") {
      if (firstPath) {
        const doc = await db.collection("users_list").doc(firstPath).get();
        if (!doc.exists) {
          res.status(404).send("Not Found");
          return;
        }
        res.status(200).json({id: doc.id, ...doc.data()});
      } else if (
        req.query.page !== undefined ||
        req.query.limit !== undefined
      ) {
        const page = parsePositiveIntQuery(req.query.page, 1);
        const limit = parsePositiveIntQuery(req.query.limit, 20, 100);
        if (page === null || limit === null) {
          res.status(400).json({
            error: "Bad Request: page must be >= 1 and limit must be 1..100",
          });
          return;
        }

        const snapshot = await db.collection("users_list").get();
        const list = snapshot.docs.map((doc) => {
          const data = doc.data();
          const rawId = data.id ?? doc.id;
          const numericId =
            typeof rawId === "number" ? rawId : Number(rawId);
          return {
            ...data,
            id: Number.isFinite(numericId) ? numericId : doc.id,
          };
        });
        list.sort((a, b) => {
          if (typeof a.id === "number" && typeof b.id === "number") {
            return a.id - b.id;
          }
          return String(a.id).localeCompare(String(b.id));
        });

        const totalCount = list.length;
        const offset = (page - 1) * limit;
        const items = list.slice(offset, offset + limit);
        const hasMore = offset + items.length < totalCount;
        res.status(200).json({items, page, limit, totalCount, hasMore});
      } else {
        const snapshot = await db.collection("users_list").get();
        const list = snapshot.docs.map((doc) => ({id: doc.id, ...doc.data()}));
        res.status(200).json(list);
      }
    } else if (req.method === "POST") {
      const userData = {
        name: req.body.name || "",
        email: req.body.email || "",
        phone: req.body.phone || "",
        website: req.body.website || "",
        address: req.body.address || {},
      };

      const id = req.body.id;
      if (id) {
        await db.collection("users_list").doc(id.toString()).set(userData);
        res.status(201).json({id, ...userData});
      } else {
        const docRef = await db.collection("users_list").add(userData);
        res.status(201).json({id: docRef.id, ...userData});
      }
    } else if (req.method === "PUT" || req.method === "PATCH") {
      if (!firstPath) {
        res.status(400).send("ID is required");
        return;
      }
      const docRef = db.collection("users_list").doc(firstPath);
      const doc = await docRef.get();
      if (!doc.exists) {
        res.status(404).send("Not Found");
        return;
      }

      const {name, email, phone, website, address} = req.body;
      if (
        (name !== undefined && typeof name !== "string") ||
        (email !== undefined && typeof email !== "string") ||
        (phone !== undefined && typeof phone !== "string") ||
        (website !== undefined && typeof website !== "string") ||
        (address !== undefined && (
          typeof address !== "object" ||
          address === null ||
          Array.isArray(address)
        ))
      ) {
        res.status(400).send("Bad Request: Invalid field types");
        return;
      }

      let updatedData: Record<string, unknown> = {};
      if (req.method === "PUT") {
        updatedData = {
          name: name || "",
          email: email || "",
          phone: phone || "",
          website: website || "",
          address: address || {},
        };
      } else {
        // PATCH: 指定されたフィールドのみを部分更新
        if (name !== undefined) updatedData.name = name;
        if (email !== undefined) updatedData.email = email;
        if (phone !== undefined) updatedData.phone = phone;
        if (website !== undefined) updatedData.website = website;
        if (address !== undefined) updatedData.address = address;

        // PATCH時、更新する項目が1つもない場合は400エラーにする
        if (Object.keys(updatedData).length === 0) {
          res.status(400).send("Bad Request: No fields specified for update");
          return;
        }
      }

      if (req.method === "PUT") {
        // PUT: ドキュメント全体を完全置換（存在確認と同一トランザクション内で実行）
        try {
          await db.runTransaction(async (transaction) => {
            const transactionDoc = await transaction.get(docRef);
            if (!transactionDoc.exists) {
              throw new Error("NOT_FOUND");
            }
            transaction.set(docRef, updatedData);
          });
          res.status(200).json({
            id: firstPath,
            ...updatedData,
          });
        } catch (error) {
          const err = error as Error;
          if (err.message === "NOT_FOUND") {
            res.status(404).send("Not Found");
            return;
          }
          throw error;
        }
      } else {
        // PATCH: 部分更新し、既存データとマージした結果を返す
        await docRef.update(updatedData);
        res.status(200).json({
          id: firstPath,
          ...doc.data(),
          ...updatedData,
        });
      }
    } else if (req.method === "DELETE") {
      if (!firstPath) {
        res.status(400).send("ID is required");
        return;
      }
      await db.collection("users_list").doc(firstPath).delete();
      res.status(200).send("OK");
    } else {
      res.status(405).send("Method Not Allowed");
    }
  } catch (error) {
    logger.error("Error handling users API: ", error);
    res.status(500).send("Internal Server Error");
  }
});

// ユーザーごとのレート制限管理 (Cloud Firestore による全インスタンス共通制御: 1分あたり最大30回)
const RATE_LIMIT_WINDOW_MS = 60 * 1000;
const MAX_REQUESTS_PER_MINUTE = 30;

type RateLimitStatus =
  | "allowed"
  | "rate_limited"
  | "account_deleting"
  | "deletion_check_failed";

type DeletionCheckState = "unverified" | "deleting" | "not_deleting";

/**
 * Checks account deletion state (fail-closed) and per-UID rate limit counter
 * (fail-open) atomically within the same Firestore transaction.
 *
 * @param {string} uid User ID.
 * @return {Promise<RateLimitStatus>} Status of deletion and rate limit checks.
 */
async function checkRateLimit(uid: string): Promise<RateLimitStatus> {
  const now = Date.now();
  const docRef = admin
    .firestore()
    .collection("rate_limits")
    .doc(`routes_${uid}`);
  const deletionStateRef = getAccountDeletionRef(uid);
  const deletionCheck: {state: DeletionCheckState} = {state: "unverified"};

  try {
    return await admin.firestore().runTransaction(async (tx) => {
      deletionCheck.state = "unverified";
      // 退会状態とレート制限を同一トランザクションで確認し、退会中の新規作成・更新を防ぐ
      const deletionSnap = await tx.get(deletionStateRef);
      if (deletionSnap.exists) {
        deletionCheck.state = "deleting";
        return "account_deleting";
      }
      deletionCheck.state = "not_deleting";

      try {
        const snap = await tx.get(docRef);
        if (!snap.exists) {
          tx.set(docRef, {
            count: 1,
            resetAt: now + RATE_LIMIT_WINDOW_MS,
          });
          return "allowed";
        }

        const data = snap.data();
        const resetAt = data?.resetAt || 0;
        const count = data?.count || 0;

        if (now > resetAt) {
          tx.set(docRef, {
            count: 1,
            resetAt: now + RATE_LIMIT_WINDOW_MS,
          });
          return "allowed";
        }

        if (count >= MAX_REQUESTS_PER_MINUTE) {
          return "rate_limited";
        }

        tx.update(docRef, {
          count: count + 1,
        });
        return "allowed";
      } catch (rateLimitError) {
        logger.error(
          "Rate limit check failed in Firestore: ",
          rateLimitError
        );
        // 退会中でないことを確認できた後のレート制限側障害はフェイルオープン
        return "allowed";
      }
    });
  } catch (error) {
    if (deletionCheck.state === "deleting") {
      return "account_deleting";
    }
    if (deletionCheck.state === "unverified") {
      logger.error(
        "Failed to check account deletion state in Firestore: ",
        error
      );
      return "deletion_check_failed";
    }
    try {
      const latestDeletionSnap = await deletionStateRef.get();
      if (latestDeletionSnap.exists) {
        return "account_deleting";
      }
    } catch (deletionCheckError) {
      logger.error(
        "Failed to recheck account deletion state in Firestore: ",
        deletionCheckError
      );
      return "deletion_check_failed";
    }
    logger.error("Rate limit check failed in Firestore: ", error);
    // 退会マーカー不在を再確認できた場合に限り、レート制限側の障害はフェイルオープン
    return "allowed";
  }
}

/**
 * Verifies deletion state (fail-closed) and rate limit (fail-open),
 * writing an HTTP error response when blocked or unavailable.
 *
 * @param {string} uid Authenticated user ID.
 * @param {object} res Express response object.
 * @return {Promise<boolean>} True if request is allowed, false if blocked.
 */
async function ensureProxyRequestAllowed(
  uid: string,
  res: {
    status: (
      code: number
    ) => { json: (body: Record<string, string>) => unknown };
  }
): Promise<boolean> {
  const rateLimitStatus = await checkRateLimit(uid);
  if (rateLimitStatus === "deletion_check_failed") {
    res.status(500).json({error: "Internal Server Error"});
    return false;
  }
  if (rateLimitStatus === "account_deleting") {
    res.status(409).json({
      error: "Conflict: Account deletion in progress",
    });
    return false;
  }
  if (rateLimitStatus === "rate_limited") {
    res.status(429).json({
      error:
        "Too Many Requests: リクエストが多すぎます。" +
        "しばらく待ってから再試行してください。",
    });
    return false;
  }
  return true;
}

/**
 * Google Routes API proxy endpoint.
 * Verifies Firebase Auth ID token and forwards request
 * to Routes API with ADC / IAM token.
 */
export const computeRoutesProxy = onRequest(async (req, res) => {
  try {
    if (req.method !== "POST") {
      res.status(405).json({error: "Method Not Allowed"});
      return;
    }

    // 1. ユーザーログイン認証チェック (Firebase Auth ID トークン)
    const uid = await getUidFromRequest(req);
    if (!uid) {
      res.status(401).json({error: "Unauthorized: ログインが必要です。"});
      return;
    }

    // 2. 退会状態およびユーザーごとのレート制限チェック (Cloud Firestore による全インスタンス共通制御)
    if (!(await ensureProxyRequestAllowed(uid, res))) {
      return;
    }

    // 3. リクエストボディの厳格なスキーマ検証・ホワイトリスト抽出
    if (!req.body || typeof req.body !== "object") {
      res.status(400).json({error: "Bad Request: リクエストボディが無効です。"});
      return;
    }

    // 未許可・未知のトップレベルプロパティのチェック
    const allowedKeys = new Set(["origin", "destination", "travelMode"]);
    const bodyKeys = Object.keys(req.body);
    if (bodyKeys.some((key) => !allowedKeys.has(key))) {
      res.status(400).json({
        error: "Bad Request: 許可されていないパラメータが含まれています。",
      });
      return;
    }

    const {origin, destination, travelMode} = req.body;
    const originLat = origin?.location?.latLng?.latitude;
    const originLng = origin?.location?.latLng?.longitude;
    const destLat = destination?.location?.latLng?.latitude;
    const destLng = destination?.location?.latLng?.longitude;

    if (
      typeof originLat !== "number" ||
      typeof originLng !== "number" ||
      typeof destLat !== "number" ||
      typeof destLng !== "number"
    ) {
      res.status(400).json({
        error: "Bad Request: origin と destination の有効な座標(数値)が必要です。",
      });
      return;
    }

    // travelMode の許可値チェック
    const allowedTravelModes = new Set([
      "DRIVE",
      "WALK",
      "BICYCLE",
      "TWO_WHEELER",
      "TRANSIT",
    ]);
    const validTravelMode =
      typeof travelMode === "string" && allowedTravelModes.has(travelMode) ?
        travelMode :
        "DRIVE";

    // 安全に再構築したリクエストボディのみ中継
    const upstreamBody = {
      origin: {
        location: {
          latLng: {
            latitude: originLat,
            longitude: originLng,
          },
        },
      },
      destination: {
        location: {
          latLng: {
            latitude: destLat,
            longitude: destLng,
          },
        },
      },
      travelMode: validTravelMode,
    };

    // 4. Google IAM / ADC によるアクセストークンの取得 (共有 10 秒タイムアウト)
    const TIMEOUT_MS = 10000;
    const deadline = Date.now() + TIMEOUT_MS;

    const auth = new GoogleAuth({
      scopes: ["https://www.googleapis.com/auth/cloud-platform"],
    });

    const remainingForAuth = deadline - Date.now();
    if (remainingForAuth <= 0) {
      throw new Error("Request deadline exceeded before authentication");
    }

    const accessToken = await getAccessTokenWithTimeout(
      auth,
      remainingForAuth
    );

    // 5. 許可されたフィールドマスクのみ通過 (不正なヘッダー注入・課金増加の防止)
    const allowedFieldMasks = new Set([
      "routes.duration",
      "routes.distanceMeters",
      "routes.polyline.encodedPolyline",
      "routes.warnings",
    ]);
    const defaultFieldMask = Array.from(allowedFieldMasks).join(",");
    const rawFieldMask = Array.isArray(req.headers["x-goog-fieldmask"]) ?
      req.headers["x-goog-fieldmask"].join(",") :
      req.headers["x-goog-fieldmask"];

    let fieldMask = defaultFieldMask;
    if (typeof rawFieldMask === "string" && rawFieldMask.trim().length > 0) {
      const filtered = rawFieldMask
        .split(",")
        .map((f) => f.trim())
        .filter((f) => allowedFieldMasks.has(f));
      if (filtered.length > 0) {
        fieldMask = filtered.join(",");
      }
    }

    // 6. Authorization: Bearer ヘッダーと
    // X-Goog-User-Project で Google Routes API に中継
    const projectId =
      process.env.GCLOUD_PROJECT ||
      process.env.GOOGLE_CLOUD_PROJECT ||
      admin.app().options.projectId;

    const requestHeaders: Record<string, string> = {
      "Content-Type": "application/json",
      "Authorization": `Bearer ${accessToken}`,
      "X-Goog-FieldMask": fieldMask,
    };
    if (projectId) {
      requestHeaders["X-Goog-User-Project"] = projectId;
    }

    const remainingForRequest = deadline - Date.now();
    if (remainingForRequest <= 0) {
      throw new Error("Request deadline exceeded before calling Routes API");
    }

    const googleResponse = await axios.post(
      "https://routes.googleapis.com/directions/v2:computeRoutes",
      upstreamBody,
      {
        headers: requestHeaders,
        timeout: remainingForRequest,
      }
    );

    res.status(200).json(googleResponse.data);
  } catch (error: unknown) {
    if (isAxiosError(error) && error.response) {
      logger.error(
        "Routes API Error: status =",
        error.response.status,
        "data =",
        JSON.stringify(error.response.data)
      );
      res.status(500).json({error: "Internal Server Error"});
      return;
    }
    logger.error("Error in computeRoutesProxy: ", error);
    res.status(500).json({error: "Internal Server Error"});
  }
});

/**
 * Google Places API (Text Search) proxy endpoint.
 * Verifies Firebase Auth ID token and forwards request
 * to Places API with ADC / IAM token.
 */
export const placesSearchProxy = onRequest(async (req, res) => {
  try {
    if (req.method !== "POST") {
      res.status(405).json({error: "Method Not Allowed"});
      return;
    }

    // 1. ユーザーログイン認証チェック (Firebase Auth ID トークン)
    const uid = await getUidFromRequest(req);
    if (!uid) {
      res.status(401).json({error: "Unauthorized: ログインが必要です。"});
      return;
    }

    // 2. 退会状態（フェイルクローズ）およびユーザーごとのレート制限チェック（フェイルオープン）
    if (!(await ensureProxyRequestAllowed(uid, res))) {
      return;
    }

    // 3. リクエストボディの厳格なスキーマ検証・ホワイトリスト抽出
    if (!req.body || typeof req.body !== "object") {
      res.status(400).json({error: "Bad Request: リクエストボディが無効です。"});
      return;
    }

    const allowedKeys = new Set([
      "textQuery",
      "languageCode",
      "maxResultCount",
    ]);
    const bodyKeys = Object.keys(req.body);
    if (bodyKeys.some((key) => !allowedKeys.has(key))) {
      res.status(400).json({
        error: "Bad Request: 許可されていないパラメータが含まれています。",
      });
      return;
    }

    const {textQuery, languageCode, maxResultCount} = req.body;
    if (
      typeof textQuery !== "string" ||
      textQuery.trim().length === 0 ||
      textQuery.length > 100
    ) {
      res.status(400).json({
        error:
          "Bad Request: textQuery は 1〜100 文字の文字列である必要があります。",
      });
      return;
    }

    const validLang =
      typeof languageCode === "string" &&
      /^[a-z]{2}(-[A-Z]{2})?$/.test(languageCode) ?
        languageCode :
        "ja";

    const validPageSize =
      typeof maxResultCount === "number" &&
      maxResultCount >= 1 &&
      maxResultCount <= 20 ?
        Math.floor(maxResultCount) :
        10;

    const upstreamBody = {
      textQuery: textQuery.trim(),
      languageCode: validLang,
      pageSize: validPageSize,
    };

    // 4. Google IAM / ADC によるアクセストークンの取得 (共有 10 秒タイムアウト)
    const TIMEOUT_MS = 10000;
    const deadline = Date.now() + TIMEOUT_MS;

    const auth = new GoogleAuth({
      scopes: ["https://www.googleapis.com/auth/cloud-platform"],
    });

    const remainingForAuth = deadline - Date.now();
    if (remainingForAuth <= 0) {
      throw new Error("Request deadline exceeded before authentication");
    }

    const accessToken = await getAccessTokenWithTimeout(
      auth,
      remainingForAuth
    );

    // 5. 許可されたフィールドマスクのみ通過
    const allowedFieldMasks = new Set([
      "places.id",
      "places.displayName",
      "places.formattedAddress",
      "places.location",
      "places.primaryType",
      "places.rating",
    ]);
    const defaultFieldMask = Array.from(allowedFieldMasks).join(",");

    const projectId =
      process.env.GCLOUD_PROJECT ||
      process.env.GOOGLE_CLOUD_PROJECT ||
      admin.app().options.projectId;

    const requestHeaders: Record<string, string> = {
      "Content-Type": "application/json",
      "Authorization": `Bearer ${accessToken}`,
      "X-Goog-FieldMask": defaultFieldMask,
    };
    if (projectId) {
      requestHeaders["X-Goog-User-Project"] = projectId;
    }

    const remainingForRequest = deadline - Date.now();
    if (remainingForRequest <= 0) {
      throw new Error("Request deadline exceeded before calling Places API");
    }

    const googleResponse = await axios.post(
      "https://places.googleapis.com/v1/places:searchText",
      upstreamBody,
      {
        headers: requestHeaders,
        timeout: remainingForRequest,
      }
    );

    res.status(200).json(googleResponse.data);
  } catch (error: unknown) {
    if (isAxiosError(error) && error.response) {
      logger.error(
        "Places API Error: status =",
        error.response.status,
        "data =",
        JSON.stringify(error.response.data)
      );
      res.status(500).json({error: "Internal Server Error"});
      return;
    }
    logger.error("Error in placesSearchProxy: ", error);
    res.status(500).json({error: "Internal Server Error"});
  }
});
