// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ai_extracted_document.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AiExtractedDocument _$AiExtractedDocumentFromJson(Map<String, dynamic> json) =>
    _AiExtractedDocument(
      title: json['title'] as String,
      summary: json['summary'] as String,
      category: $enumDecode(_$AiDocumentCategoryEnumMap, json['category']),
      amount: (json['amount'] as num?)?.toInt(),
      date: json['date'] as String?,
      tags:
          (json['tags'] as List<dynamic>?)?.map((e) => e as String).toList() ??
          const <String>[],
    );

Map<String, dynamic> _$AiExtractedDocumentToJson(
  _AiExtractedDocument instance,
) => <String, dynamic>{
  'title': instance.title,
  'summary': instance.summary,
  'category': _$AiDocumentCategoryEnumMap[instance.category]!,
  'amount': instance.amount,
  'date': instance.date,
  'tags': instance.tags,
};

const _$AiDocumentCategoryEnumMap = {
  AiDocumentCategory.work: 'work',
  AiDocumentCategory.personal: 'personal',
  AiDocumentCategory.idea: 'idea',
};
