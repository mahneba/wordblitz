// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $VocabSetsTable extends VocabSets
    with TableInfo<$VocabSetsTable, VocabSet> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $VocabSetsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      additionalChecks:
          GeneratedColumn.checkTextLength(minTextLength: 1, maxTextLength: 200),
      type: DriftSqlType.string,
      requiredDuringInsert: true);
  static const VerificationMeta _sourceLanguageMeta =
      const VerificationMeta('sourceLanguage');
  @override
  late final GeneratedColumn<String> sourceLanguage = GeneratedColumn<String>(
      'source_language', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('de'));
  static const VerificationMeta _targetLanguageMeta =
      const VerificationMeta('targetLanguage');
  @override
  late final GeneratedColumn<String> targetLanguage = GeneratedColumn<String>(
      'target_language', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('en'));
  static const VerificationMeta _importedAtMeta =
      const VerificationMeta('importedAt');
  @override
  late final GeneratedColumn<DateTime> importedAt = GeneratedColumn<DateTime>(
      'imported_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns =>
      [id, name, sourceLanguage, targetLanguage, importedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'vocab_sets';
  @override
  VerificationContext validateIntegrity(Insertable<VocabSet> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('source_language')) {
      context.handle(
          _sourceLanguageMeta,
          sourceLanguage.isAcceptableOrUnknown(
              data['source_language']!, _sourceLanguageMeta));
    }
    if (data.containsKey('target_language')) {
      context.handle(
          _targetLanguageMeta,
          targetLanguage.isAcceptableOrUnknown(
              data['target_language']!, _targetLanguageMeta));
    }
    if (data.containsKey('imported_at')) {
      context.handle(
          _importedAtMeta,
          importedAt.isAcceptableOrUnknown(
              data['imported_at']!, _importedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  VocabSet map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return VocabSet(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      sourceLanguage: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}source_language'])!,
      targetLanguage: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}target_language'])!,
      importedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}imported_at'])!,
    );
  }

  @override
  $VocabSetsTable createAlias(String alias) {
    return $VocabSetsTable(attachedDatabase, alias);
  }
}

class VocabSet extends DataClass implements Insertable<VocabSet> {
  final int id;
  final String name;
  final String sourceLanguage;
  final String targetLanguage;
  final DateTime importedAt;
  const VocabSet(
      {required this.id,
      required this.name,
      required this.sourceLanguage,
      required this.targetLanguage,
      required this.importedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['source_language'] = Variable<String>(sourceLanguage);
    map['target_language'] = Variable<String>(targetLanguage);
    map['imported_at'] = Variable<DateTime>(importedAt);
    return map;
  }

  VocabSetsCompanion toCompanion(bool nullToAbsent) {
    return VocabSetsCompanion(
      id: Value(id),
      name: Value(name),
      sourceLanguage: Value(sourceLanguage),
      targetLanguage: Value(targetLanguage),
      importedAt: Value(importedAt),
    );
  }

  factory VocabSet.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return VocabSet(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      sourceLanguage: serializer.fromJson<String>(json['sourceLanguage']),
      targetLanguage: serializer.fromJson<String>(json['targetLanguage']),
      importedAt: serializer.fromJson<DateTime>(json['importedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'sourceLanguage': serializer.toJson<String>(sourceLanguage),
      'targetLanguage': serializer.toJson<String>(targetLanguage),
      'importedAt': serializer.toJson<DateTime>(importedAt),
    };
  }

  VocabSet copyWith(
          {int? id,
          String? name,
          String? sourceLanguage,
          String? targetLanguage,
          DateTime? importedAt}) =>
      VocabSet(
        id: id ?? this.id,
        name: name ?? this.name,
        sourceLanguage: sourceLanguage ?? this.sourceLanguage,
        targetLanguage: targetLanguage ?? this.targetLanguage,
        importedAt: importedAt ?? this.importedAt,
      );
  VocabSet copyWithCompanion(VocabSetsCompanion data) {
    return VocabSet(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      sourceLanguage: data.sourceLanguage.present
          ? data.sourceLanguage.value
          : this.sourceLanguage,
      targetLanguage: data.targetLanguage.present
          ? data.targetLanguage.value
          : this.targetLanguage,
      importedAt:
          data.importedAt.present ? data.importedAt.value : this.importedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('VocabSet(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('sourceLanguage: $sourceLanguage, ')
          ..write('targetLanguage: $targetLanguage, ')
          ..write('importedAt: $importedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, name, sourceLanguage, targetLanguage, importedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is VocabSet &&
          other.id == this.id &&
          other.name == this.name &&
          other.sourceLanguage == this.sourceLanguage &&
          other.targetLanguage == this.targetLanguage &&
          other.importedAt == this.importedAt);
}

class VocabSetsCompanion extends UpdateCompanion<VocabSet> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> sourceLanguage;
  final Value<String> targetLanguage;
  final Value<DateTime> importedAt;
  const VocabSetsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.sourceLanguage = const Value.absent(),
    this.targetLanguage = const Value.absent(),
    this.importedAt = const Value.absent(),
  });
  VocabSetsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.sourceLanguage = const Value.absent(),
    this.targetLanguage = const Value.absent(),
    this.importedAt = const Value.absent(),
  }) : name = Value(name);
  static Insertable<VocabSet> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? sourceLanguage,
    Expression<String>? targetLanguage,
    Expression<DateTime>? importedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (sourceLanguage != null) 'source_language': sourceLanguage,
      if (targetLanguage != null) 'target_language': targetLanguage,
      if (importedAt != null) 'imported_at': importedAt,
    });
  }

  VocabSetsCompanion copyWith(
      {Value<int>? id,
      Value<String>? name,
      Value<String>? sourceLanguage,
      Value<String>? targetLanguage,
      Value<DateTime>? importedAt}) {
    return VocabSetsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      sourceLanguage: sourceLanguage ?? this.sourceLanguage,
      targetLanguage: targetLanguage ?? this.targetLanguage,
      importedAt: importedAt ?? this.importedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (sourceLanguage.present) {
      map['source_language'] = Variable<String>(sourceLanguage.value);
    }
    if (targetLanguage.present) {
      map['target_language'] = Variable<String>(targetLanguage.value);
    }
    if (importedAt.present) {
      map['imported_at'] = Variable<DateTime>(importedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('VocabSetsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('sourceLanguage: $sourceLanguage, ')
          ..write('targetLanguage: $targetLanguage, ')
          ..write('importedAt: $importedAt')
          ..write(')'))
        .toString();
  }
}

class $WordPairsTable extends WordPairs
    with TableInfo<$WordPairsTable, WordPair> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WordPairsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _setIdMeta = const VerificationMeta('setId');
  @override
  late final GeneratedColumn<int> setId = GeneratedColumn<int>(
      'set_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES vocab_sets (id) ON DELETE CASCADE'));
  static const VerificationMeta _termMeta = const VerificationMeta('term');
  @override
  late final GeneratedColumn<String> term = GeneratedColumn<String>(
      'term', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _definitionMeta =
      const VerificationMeta('definition');
  @override
  late final GeneratedColumn<String> definition = GeneratedColumn<String>(
      'definition', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _termContextMeta =
      const VerificationMeta('termContext');
  @override
  late final GeneratedColumn<String> termContext = GeneratedColumn<String>(
      'term_context', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _definitionContextMeta =
      const VerificationMeta('definitionContext');
  @override
  late final GeneratedColumn<String> definitionContext =
      GeneratedColumn<String>('definition_context', aliasedName, true,
          type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _easeFactorMeta =
      const VerificationMeta('easeFactor');
  @override
  late final GeneratedColumn<double> easeFactor = GeneratedColumn<double>(
      'ease_factor', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(2.5));
  static const VerificationMeta _intervalMeta =
      const VerificationMeta('interval');
  @override
  late final GeneratedColumn<int> interval = GeneratedColumn<int>(
      'interval', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(1));
  static const VerificationMeta _repetitionsMeta =
      const VerificationMeta('repetitions');
  @override
  late final GeneratedColumn<int> repetitions = GeneratedColumn<int>(
      'repetitions', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _nextReviewDateMeta =
      const VerificationMeta('nextReviewDate');
  @override
  late final GeneratedColumn<DateTime> nextReviewDate =
      GeneratedColumn<DateTime>('next_review_date', aliasedName, false,
          type: DriftSqlType.dateTime,
          requiredDuringInsert: false,
          defaultValue: currentDateAndTime);
  static const VerificationMeta _timesShownMeta =
      const VerificationMeta('timesShown');
  @override
  late final GeneratedColumn<int> timesShown = GeneratedColumn<int>(
      'times_shown', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  @override
  List<GeneratedColumn> get $columns => [
        id,
        setId,
        term,
        definition,
        termContext,
        definitionContext,
        easeFactor,
        interval,
        repetitions,
        nextReviewDate,
        timesShown
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'word_pairs';
  @override
  VerificationContext validateIntegrity(Insertable<WordPair> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('set_id')) {
      context.handle(
          _setIdMeta, setId.isAcceptableOrUnknown(data['set_id']!, _setIdMeta));
    } else if (isInserting) {
      context.missing(_setIdMeta);
    }
    if (data.containsKey('term')) {
      context.handle(
          _termMeta, term.isAcceptableOrUnknown(data['term']!, _termMeta));
    } else if (isInserting) {
      context.missing(_termMeta);
    }
    if (data.containsKey('definition')) {
      context.handle(
          _definitionMeta,
          definition.isAcceptableOrUnknown(
              data['definition']!, _definitionMeta));
    } else if (isInserting) {
      context.missing(_definitionMeta);
    }
    if (data.containsKey('term_context')) {
      context.handle(
          _termContextMeta,
          termContext.isAcceptableOrUnknown(
              data['term_context']!, _termContextMeta));
    }
    if (data.containsKey('definition_context')) {
      context.handle(
          _definitionContextMeta,
          definitionContext.isAcceptableOrUnknown(
              data['definition_context']!, _definitionContextMeta));
    }
    if (data.containsKey('ease_factor')) {
      context.handle(
          _easeFactorMeta,
          easeFactor.isAcceptableOrUnknown(
              data['ease_factor']!, _easeFactorMeta));
    }
    if (data.containsKey('interval')) {
      context.handle(_intervalMeta,
          interval.isAcceptableOrUnknown(data['interval']!, _intervalMeta));
    }
    if (data.containsKey('repetitions')) {
      context.handle(
          _repetitionsMeta,
          repetitions.isAcceptableOrUnknown(
              data['repetitions']!, _repetitionsMeta));
    }
    if (data.containsKey('next_review_date')) {
      context.handle(
          _nextReviewDateMeta,
          nextReviewDate.isAcceptableOrUnknown(
              data['next_review_date']!, _nextReviewDateMeta));
    }
    if (data.containsKey('times_shown')) {
      context.handle(
          _timesShownMeta,
          timesShown.isAcceptableOrUnknown(
              data['times_shown']!, _timesShownMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WordPair map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WordPair(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      setId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}set_id'])!,
      term: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}term'])!,
      definition: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}definition'])!,
      termContext: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}term_context']),
      definitionContext: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}definition_context']),
      easeFactor: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}ease_factor'])!,
      interval: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}interval'])!,
      repetitions: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}repetitions'])!,
      nextReviewDate: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}next_review_date'])!,
      timesShown: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}times_shown'])!,
    );
  }

  @override
  $WordPairsTable createAlias(String alias) {
    return $WordPairsTable(attachedDatabase, alias);
  }
}

class WordPair extends DataClass implements Insertable<WordPair> {
  final int id;
  final int setId;
  final String term;
  final String definition;
  final String? termContext;
  final String? definitionContext;
  final double easeFactor;
  final int interval;
  final int repetitions;
  final DateTime nextReviewDate;
  final int timesShown;
  const WordPair(
      {required this.id,
      required this.setId,
      required this.term,
      required this.definition,
      this.termContext,
      this.definitionContext,
      required this.easeFactor,
      required this.interval,
      required this.repetitions,
      required this.nextReviewDate,
      required this.timesShown});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['set_id'] = Variable<int>(setId);
    map['term'] = Variable<String>(term);
    map['definition'] = Variable<String>(definition);
    if (!nullToAbsent || termContext != null) {
      map['term_context'] = Variable<String>(termContext);
    }
    if (!nullToAbsent || definitionContext != null) {
      map['definition_context'] = Variable<String>(definitionContext);
    }
    map['ease_factor'] = Variable<double>(easeFactor);
    map['interval'] = Variable<int>(interval);
    map['repetitions'] = Variable<int>(repetitions);
    map['next_review_date'] = Variable<DateTime>(nextReviewDate);
    map['times_shown'] = Variable<int>(timesShown);
    return map;
  }

  WordPairsCompanion toCompanion(bool nullToAbsent) {
    return WordPairsCompanion(
      id: Value(id),
      setId: Value(setId),
      term: Value(term),
      definition: Value(definition),
      termContext: termContext == null && nullToAbsent
          ? const Value.absent()
          : Value(termContext),
      definitionContext: definitionContext == null && nullToAbsent
          ? const Value.absent()
          : Value(definitionContext),
      easeFactor: Value(easeFactor),
      interval: Value(interval),
      repetitions: Value(repetitions),
      nextReviewDate: Value(nextReviewDate),
      timesShown: Value(timesShown),
    );
  }

  factory WordPair.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WordPair(
      id: serializer.fromJson<int>(json['id']),
      setId: serializer.fromJson<int>(json['setId']),
      term: serializer.fromJson<String>(json['term']),
      definition: serializer.fromJson<String>(json['definition']),
      termContext: serializer.fromJson<String?>(json['termContext']),
      definitionContext:
          serializer.fromJson<String?>(json['definitionContext']),
      easeFactor: serializer.fromJson<double>(json['easeFactor']),
      interval: serializer.fromJson<int>(json['interval']),
      repetitions: serializer.fromJson<int>(json['repetitions']),
      nextReviewDate: serializer.fromJson<DateTime>(json['nextReviewDate']),
      timesShown: serializer.fromJson<int>(json['timesShown']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'setId': serializer.toJson<int>(setId),
      'term': serializer.toJson<String>(term),
      'definition': serializer.toJson<String>(definition),
      'termContext': serializer.toJson<String?>(termContext),
      'definitionContext': serializer.toJson<String?>(definitionContext),
      'easeFactor': serializer.toJson<double>(easeFactor),
      'interval': serializer.toJson<int>(interval),
      'repetitions': serializer.toJson<int>(repetitions),
      'nextReviewDate': serializer.toJson<DateTime>(nextReviewDate),
      'timesShown': serializer.toJson<int>(timesShown),
    };
  }

  WordPair copyWith(
          {int? id,
          int? setId,
          String? term,
          String? definition,
          Value<String?> termContext = const Value.absent(),
          Value<String?> definitionContext = const Value.absent(),
          double? easeFactor,
          int? interval,
          int? repetitions,
          DateTime? nextReviewDate,
          int? timesShown}) =>
      WordPair(
        id: id ?? this.id,
        setId: setId ?? this.setId,
        term: term ?? this.term,
        definition: definition ?? this.definition,
        termContext: termContext.present ? termContext.value : this.termContext,
        definitionContext: definitionContext.present
            ? definitionContext.value
            : this.definitionContext,
        easeFactor: easeFactor ?? this.easeFactor,
        interval: interval ?? this.interval,
        repetitions: repetitions ?? this.repetitions,
        nextReviewDate: nextReviewDate ?? this.nextReviewDate,
        timesShown: timesShown ?? this.timesShown,
      );
  WordPair copyWithCompanion(WordPairsCompanion data) {
    return WordPair(
      id: data.id.present ? data.id.value : this.id,
      setId: data.setId.present ? data.setId.value : this.setId,
      term: data.term.present ? data.term.value : this.term,
      definition:
          data.definition.present ? data.definition.value : this.definition,
      termContext:
          data.termContext.present ? data.termContext.value : this.termContext,
      definitionContext: data.definitionContext.present
          ? data.definitionContext.value
          : this.definitionContext,
      easeFactor:
          data.easeFactor.present ? data.easeFactor.value : this.easeFactor,
      interval: data.interval.present ? data.interval.value : this.interval,
      repetitions:
          data.repetitions.present ? data.repetitions.value : this.repetitions,
      nextReviewDate: data.nextReviewDate.present
          ? data.nextReviewDate.value
          : this.nextReviewDate,
      timesShown:
          data.timesShown.present ? data.timesShown.value : this.timesShown,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WordPair(')
          ..write('id: $id, ')
          ..write('setId: $setId, ')
          ..write('term: $term, ')
          ..write('definition: $definition, ')
          ..write('termContext: $termContext, ')
          ..write('definitionContext: $definitionContext, ')
          ..write('easeFactor: $easeFactor, ')
          ..write('interval: $interval, ')
          ..write('repetitions: $repetitions, ')
          ..write('nextReviewDate: $nextReviewDate, ')
          ..write('timesShown: $timesShown')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      setId,
      term,
      definition,
      termContext,
      definitionContext,
      easeFactor,
      interval,
      repetitions,
      nextReviewDate,
      timesShown);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WordPair &&
          other.id == this.id &&
          other.setId == this.setId &&
          other.term == this.term &&
          other.definition == this.definition &&
          other.termContext == this.termContext &&
          other.definitionContext == this.definitionContext &&
          other.easeFactor == this.easeFactor &&
          other.interval == this.interval &&
          other.repetitions == this.repetitions &&
          other.nextReviewDate == this.nextReviewDate &&
          other.timesShown == this.timesShown);
}

class WordPairsCompanion extends UpdateCompanion<WordPair> {
  final Value<int> id;
  final Value<int> setId;
  final Value<String> term;
  final Value<String> definition;
  final Value<String?> termContext;
  final Value<String?> definitionContext;
  final Value<double> easeFactor;
  final Value<int> interval;
  final Value<int> repetitions;
  final Value<DateTime> nextReviewDate;
  final Value<int> timesShown;
  const WordPairsCompanion({
    this.id = const Value.absent(),
    this.setId = const Value.absent(),
    this.term = const Value.absent(),
    this.definition = const Value.absent(),
    this.termContext = const Value.absent(),
    this.definitionContext = const Value.absent(),
    this.easeFactor = const Value.absent(),
    this.interval = const Value.absent(),
    this.repetitions = const Value.absent(),
    this.nextReviewDate = const Value.absent(),
    this.timesShown = const Value.absent(),
  });
  WordPairsCompanion.insert({
    this.id = const Value.absent(),
    required int setId,
    required String term,
    required String definition,
    this.termContext = const Value.absent(),
    this.definitionContext = const Value.absent(),
    this.easeFactor = const Value.absent(),
    this.interval = const Value.absent(),
    this.repetitions = const Value.absent(),
    this.nextReviewDate = const Value.absent(),
    this.timesShown = const Value.absent(),
  })  : setId = Value(setId),
        term = Value(term),
        definition = Value(definition);
  static Insertable<WordPair> custom({
    Expression<int>? id,
    Expression<int>? setId,
    Expression<String>? term,
    Expression<String>? definition,
    Expression<String>? termContext,
    Expression<String>? definitionContext,
    Expression<double>? easeFactor,
    Expression<int>? interval,
    Expression<int>? repetitions,
    Expression<DateTime>? nextReviewDate,
    Expression<int>? timesShown,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (setId != null) 'set_id': setId,
      if (term != null) 'term': term,
      if (definition != null) 'definition': definition,
      if (termContext != null) 'term_context': termContext,
      if (definitionContext != null) 'definition_context': definitionContext,
      if (easeFactor != null) 'ease_factor': easeFactor,
      if (interval != null) 'interval': interval,
      if (repetitions != null) 'repetitions': repetitions,
      if (nextReviewDate != null) 'next_review_date': nextReviewDate,
      if (timesShown != null) 'times_shown': timesShown,
    });
  }

  WordPairsCompanion copyWith(
      {Value<int>? id,
      Value<int>? setId,
      Value<String>? term,
      Value<String>? definition,
      Value<String?>? termContext,
      Value<String?>? definitionContext,
      Value<double>? easeFactor,
      Value<int>? interval,
      Value<int>? repetitions,
      Value<DateTime>? nextReviewDate,
      Value<int>? timesShown}) {
    return WordPairsCompanion(
      id: id ?? this.id,
      setId: setId ?? this.setId,
      term: term ?? this.term,
      definition: definition ?? this.definition,
      termContext: termContext ?? this.termContext,
      definitionContext: definitionContext ?? this.definitionContext,
      easeFactor: easeFactor ?? this.easeFactor,
      interval: interval ?? this.interval,
      repetitions: repetitions ?? this.repetitions,
      nextReviewDate: nextReviewDate ?? this.nextReviewDate,
      timesShown: timesShown ?? this.timesShown,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (setId.present) {
      map['set_id'] = Variable<int>(setId.value);
    }
    if (term.present) {
      map['term'] = Variable<String>(term.value);
    }
    if (definition.present) {
      map['definition'] = Variable<String>(definition.value);
    }
    if (termContext.present) {
      map['term_context'] = Variable<String>(termContext.value);
    }
    if (definitionContext.present) {
      map['definition_context'] = Variable<String>(definitionContext.value);
    }
    if (easeFactor.present) {
      map['ease_factor'] = Variable<double>(easeFactor.value);
    }
    if (interval.present) {
      map['interval'] = Variable<int>(interval.value);
    }
    if (repetitions.present) {
      map['repetitions'] = Variable<int>(repetitions.value);
    }
    if (nextReviewDate.present) {
      map['next_review_date'] = Variable<DateTime>(nextReviewDate.value);
    }
    if (timesShown.present) {
      map['times_shown'] = Variable<int>(timesShown.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WordPairsCompanion(')
          ..write('id: $id, ')
          ..write('setId: $setId, ')
          ..write('term: $term, ')
          ..write('definition: $definition, ')
          ..write('termContext: $termContext, ')
          ..write('definitionContext: $definitionContext, ')
          ..write('easeFactor: $easeFactor, ')
          ..write('interval: $interval, ')
          ..write('repetitions: $repetitions, ')
          ..write('nextReviewDate: $nextReviewDate, ')
          ..write('timesShown: $timesShown')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $VocabSetsTable vocabSets = $VocabSetsTable(this);
  late final $WordPairsTable wordPairs = $WordPairsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [vocabSets, wordPairs];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules(
        [
          WritePropagation(
            on: TableUpdateQuery.onTableName('vocab_sets',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('word_pairs', kind: UpdateKind.delete),
            ],
          ),
        ],
      );
}

typedef $$VocabSetsTableCreateCompanionBuilder = VocabSetsCompanion Function({
  Value<int> id,
  required String name,
  Value<String> sourceLanguage,
  Value<String> targetLanguage,
  Value<DateTime> importedAt,
});
typedef $$VocabSetsTableUpdateCompanionBuilder = VocabSetsCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<String> sourceLanguage,
  Value<String> targetLanguage,
  Value<DateTime> importedAt,
});

class $$VocabSetsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $VocabSetsTable,
    VocabSet,
    $$VocabSetsTableFilterComposer,
    $$VocabSetsTableOrderingComposer,
    $$VocabSetsTableCreateCompanionBuilder,
    $$VocabSetsTableUpdateCompanionBuilder> {
  $$VocabSetsTableTableManager(_$AppDatabase db, $VocabSetsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          filteringComposer:
              $$VocabSetsTableFilterComposer(ComposerState(db, table)),
          orderingComposer:
              $$VocabSetsTableOrderingComposer(ComposerState(db, table)),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String> sourceLanguage = const Value.absent(),
            Value<String> targetLanguage = const Value.absent(),
            Value<DateTime> importedAt = const Value.absent(),
          }) =>
              VocabSetsCompanion(
            id: id,
            name: name,
            sourceLanguage: sourceLanguage,
            targetLanguage: targetLanguage,
            importedAt: importedAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String name,
            Value<String> sourceLanguage = const Value.absent(),
            Value<String> targetLanguage = const Value.absent(),
            Value<DateTime> importedAt = const Value.absent(),
          }) =>
              VocabSetsCompanion.insert(
            id: id,
            name: name,
            sourceLanguage: sourceLanguage,
            targetLanguage: targetLanguage,
            importedAt: importedAt,
          ),
        ));
}

class $$VocabSetsTableFilterComposer
    extends FilterComposer<_$AppDatabase, $VocabSetsTable> {
  $$VocabSetsTableFilterComposer(super.$state);
  ColumnFilters<int> get id => $state.composableBuilder(
      column: $state.table.id,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get name => $state.composableBuilder(
      column: $state.table.name,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get sourceLanguage => $state.composableBuilder(
      column: $state.table.sourceLanguage,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get targetLanguage => $state.composableBuilder(
      column: $state.table.targetLanguage,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<DateTime> get importedAt => $state.composableBuilder(
      column: $state.table.importedAt,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ComposableFilter wordPairsRefs(
      ComposableFilter Function($$WordPairsTableFilterComposer f) f) {
    final $$WordPairsTableFilterComposer composer = $state.composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $state.db.wordPairs,
        getReferencedColumn: (t) => t.setId,
        builder: (joinBuilder, parentComposers) =>
            $$WordPairsTableFilterComposer(ComposerState(
                $state.db, $state.db.wordPairs, joinBuilder, parentComposers)));
    return f(composer);
  }
}

class $$VocabSetsTableOrderingComposer
    extends OrderingComposer<_$AppDatabase, $VocabSetsTable> {
  $$VocabSetsTableOrderingComposer(super.$state);
  ColumnOrderings<int> get id => $state.composableBuilder(
      column: $state.table.id,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get name => $state.composableBuilder(
      column: $state.table.name,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get sourceLanguage => $state.composableBuilder(
      column: $state.table.sourceLanguage,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get targetLanguage => $state.composableBuilder(
      column: $state.table.targetLanguage,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<DateTime> get importedAt => $state.composableBuilder(
      column: $state.table.importedAt,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));
}

typedef $$WordPairsTableCreateCompanionBuilder = WordPairsCompanion Function({
  Value<int> id,
  required int setId,
  required String term,
  required String definition,
  Value<String?> termContext,
  Value<String?> definitionContext,
  Value<double> easeFactor,
  Value<int> interval,
  Value<int> repetitions,
  Value<DateTime> nextReviewDate,
  Value<int> timesShown,
});
typedef $$WordPairsTableUpdateCompanionBuilder = WordPairsCompanion Function({
  Value<int> id,
  Value<int> setId,
  Value<String> term,
  Value<String> definition,
  Value<String?> termContext,
  Value<String?> definitionContext,
  Value<double> easeFactor,
  Value<int> interval,
  Value<int> repetitions,
  Value<DateTime> nextReviewDate,
  Value<int> timesShown,
});

class $$WordPairsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $WordPairsTable,
    WordPair,
    $$WordPairsTableFilterComposer,
    $$WordPairsTableOrderingComposer,
    $$WordPairsTableCreateCompanionBuilder,
    $$WordPairsTableUpdateCompanionBuilder> {
  $$WordPairsTableTableManager(_$AppDatabase db, $WordPairsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          filteringComposer:
              $$WordPairsTableFilterComposer(ComposerState(db, table)),
          orderingComposer:
              $$WordPairsTableOrderingComposer(ComposerState(db, table)),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> setId = const Value.absent(),
            Value<String> term = const Value.absent(),
            Value<String> definition = const Value.absent(),
            Value<String?> termContext = const Value.absent(),
            Value<String?> definitionContext = const Value.absent(),
            Value<double> easeFactor = const Value.absent(),
            Value<int> interval = const Value.absent(),
            Value<int> repetitions = const Value.absent(),
            Value<DateTime> nextReviewDate = const Value.absent(),
            Value<int> timesShown = const Value.absent(),
          }) =>
              WordPairsCompanion(
            id: id,
            setId: setId,
            term: term,
            definition: definition,
            termContext: termContext,
            definitionContext: definitionContext,
            easeFactor: easeFactor,
            interval: interval,
            repetitions: repetitions,
            nextReviewDate: nextReviewDate,
            timesShown: timesShown,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int setId,
            required String term,
            required String definition,
            Value<String?> termContext = const Value.absent(),
            Value<String?> definitionContext = const Value.absent(),
            Value<double> easeFactor = const Value.absent(),
            Value<int> interval = const Value.absent(),
            Value<int> repetitions = const Value.absent(),
            Value<DateTime> nextReviewDate = const Value.absent(),
            Value<int> timesShown = const Value.absent(),
          }) =>
              WordPairsCompanion.insert(
            id: id,
            setId: setId,
            term: term,
            definition: definition,
            termContext: termContext,
            definitionContext: definitionContext,
            easeFactor: easeFactor,
            interval: interval,
            repetitions: repetitions,
            nextReviewDate: nextReviewDate,
            timesShown: timesShown,
          ),
        ));
}

class $$WordPairsTableFilterComposer
    extends FilterComposer<_$AppDatabase, $WordPairsTable> {
  $$WordPairsTableFilterComposer(super.$state);
  ColumnFilters<int> get id => $state.composableBuilder(
      column: $state.table.id,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get term => $state.composableBuilder(
      column: $state.table.term,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get definition => $state.composableBuilder(
      column: $state.table.definition,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get termContext => $state.composableBuilder(
      column: $state.table.termContext,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get definitionContext => $state.composableBuilder(
      column: $state.table.definitionContext,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<double> get easeFactor => $state.composableBuilder(
      column: $state.table.easeFactor,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<int> get interval => $state.composableBuilder(
      column: $state.table.interval,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<int> get repetitions => $state.composableBuilder(
      column: $state.table.repetitions,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<DateTime> get nextReviewDate => $state.composableBuilder(
      column: $state.table.nextReviewDate,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<int> get timesShown => $state.composableBuilder(
      column: $state.table.timesShown,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  $$VocabSetsTableFilterComposer get setId {
    final $$VocabSetsTableFilterComposer composer = $state.composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.setId,
        referencedTable: $state.db.vocabSets,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder, parentComposers) =>
            $$VocabSetsTableFilterComposer(ComposerState(
                $state.db, $state.db.vocabSets, joinBuilder, parentComposers)));
    return composer;
  }
}

class $$WordPairsTableOrderingComposer
    extends OrderingComposer<_$AppDatabase, $WordPairsTable> {
  $$WordPairsTableOrderingComposer(super.$state);
  ColumnOrderings<int> get id => $state.composableBuilder(
      column: $state.table.id,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get term => $state.composableBuilder(
      column: $state.table.term,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get definition => $state.composableBuilder(
      column: $state.table.definition,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get termContext => $state.composableBuilder(
      column: $state.table.termContext,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get definitionContext => $state.composableBuilder(
      column: $state.table.definitionContext,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<double> get easeFactor => $state.composableBuilder(
      column: $state.table.easeFactor,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<int> get interval => $state.composableBuilder(
      column: $state.table.interval,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<int> get repetitions => $state.composableBuilder(
      column: $state.table.repetitions,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<DateTime> get nextReviewDate => $state.composableBuilder(
      column: $state.table.nextReviewDate,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<int> get timesShown => $state.composableBuilder(
      column: $state.table.timesShown,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  $$VocabSetsTableOrderingComposer get setId {
    final $$VocabSetsTableOrderingComposer composer = $state.composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.setId,
        referencedTable: $state.db.vocabSets,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder, parentComposers) =>
            $$VocabSetsTableOrderingComposer(ComposerState(
                $state.db, $state.db.vocabSets, joinBuilder, parentComposers)));
    return composer;
  }
}

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$VocabSetsTableTableManager get vocabSets =>
      $$VocabSetsTableTableManager(_db, _db.vocabSets);
  $$WordPairsTableTableManager get wordPairs =>
      $$WordPairsTableTableManager(_db, _db.wordPairs);
}
