// coverage:ignore-file
import 'package:firebase_ai/firebase_ai.dart';
import 'package:flutter_sample/src/core/config/env_config.dart';
import 'package:flutter_sample/src/features/chat/data/chat_repository.dart';
import 'package:flutter_sample/src/features/chat/data/gemini_api_client.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'chat_provider.g.dart';

/// チャットのリポジトリを提供するプロバイダー
@Riverpod(keepAlive: true)
ChatRepository chatRepository(Ref ref) {
  final config = ref.watch(envConfigProvider);

  // useAgentPlatform フラグによりエンタープライズ版 (agentPlatform) と
  // 標準デベロッパー版 (googleAI) を使い分ける
  final aiProvider = config.useAgentPlatform
      ? FirebaseAI.agentPlatform()
      : FirebaseAI.googleAI();

  // gemini-3.5 シリーズはデフォルト挙動に任せるため generationConfig を指定しない
  final isGemini35 = config.aiModel.contains('gemini-3.5');

  final model = aiProvider.generativeModel(
    model: config.aiModel,
    generationConfig: isGemini35 ? null : GenerationConfig(temperature: 0.7),
    systemInstruction: Content.system(
      'You are a helpful AI assistant. '
      'Always refer to the [System Information] provided in the user prompt '
      'for current local date, time, and timezone. '
      'You can perform app operations (such as managing memos and theme) '
      'by calling the provided tools when requested.',
    ),
    tools: [Tool.functionDeclarations(chatFunctionDeclarations)],
  );

  // 構造化出力（写真からの自動入力）専用のステートレスモデル
  // 会話履歴（ChatSession）および Function Calling（tools）とは分離し、
  // gemini-3.5 系でも temperature は指定せず responseMimeType / responseSchema のみ設定する
  final structuredModel = aiProvider.generativeModel(
    model: config.aiModel,
    generationConfig: GenerationConfig(
      responseMimeType: 'application/json',
      responseSchema: aiDocumentResponseSchema,
    ),
    systemInstruction: Content.system(
      'You are a document extraction assistant. '
      'Analyze the provided image (receipt, business card, handwritten note, '
      'or document) and return strictly structured JSON matching the provided '
      'schema. Classify category as work, personal, or idea, and include '
      'document type keywords (such as receipt or business card) in tags when '
      'applicable. Use null for amount or date if not clearly present.',
    ),
  );

  // GeminiApiClient を生成して注入
  final apiClient = GeminiApiClient(
    model.startChat(),
    structuredModel: structuredModel,
  );
  return ChatRepository(apiClient: apiClient);
}
