import 'package:adapt_iq/features/adaptive_learning/data/models/learning_module_model.dart';
import 'package:adapt_iq/features/adaptive_learning/domain/entities/learning_module.dart';

class MockCurriculumSeed {
  MockCurriculumSeed._();

  static List<LearningModuleModel> getInitialModules() {
    return [
      const LearningModuleModel(
        id: 'mod_clean_arch',
        title: 'Clean Architecture: Strict Domain Boundary Decoupling',
        topic: 'Mobile Systems Architecture',
        estimatedMinutes: 40,
        format: ContentFormat.deepArchitecture,
        difficulty: ModuleDifficulty.advanced,
        progress: 0.25,
        isCachedOffline: true,
        summary:
            'Master Uncle Bob’s Clean Architecture inside Flutter. Decouple domain entities and business rules from frameworks, UI, and external database adapters.',
        bulletPoints: [
          'Domain Entities: Pure Dart with zero Flutter dependencies.',
          'Repository Interfaces in Domain vs Implementations in Data.',
          'Result/Either functional error boundary encapsulation.',
          'Presentation layer state machines and reactive view bindings.',
        ],
      ),
      const LearningModuleModel(
        id: 'mod_micro_immutability',
        title: '3-Min Micro-Bite: Sealed Classes & Pattern Matching',
        topic: 'Dart Modern Syntax',
        estimatedMinutes: 3,
        format: ContentFormat.microSummary,
        difficulty: ModuleDifficulty.beginner,
        progress: 0.0,
        isCachedOffline: true,
        summary:
            'A lightning 3-minute digestible refresher on Dart 3 sealed classes, exhaustive pattern matching, and record destructuring.',
        bulletPoints: [
          'Sealed classes guarantee compile-time exhaustiveness.',
          'Pattern switch expressions eliminate boilerplate if-else ladders.',
          'Zero cognitive overload: short code examples with instant visual clarity.',
        ],
      ),
      const LearningModuleModel(
        id: 'mod_offline_hive',
        title: 'Zero-Cloud Local Persistence: Hive & SQLite Engines',
        topic: 'Privacy & Storage',
        estimatedMinutes: 20,
        format: ContentFormat.interactiveCode,
        difficulty: ModuleDifficulty.intermediate,
        progress: 0.7,
        isCachedOffline: true,
        summary:
            'Build zero-latency, local-only offline storage models. Learn binary serialization, box compression, and privacy-preserving data wiping.',
        bulletPoints: [
          'Direct disk read/write benchmarks comparing Hive vs SQLite.',
          'TypeAdapter registration and schema versioning.',
          'Air-gapped security guarantees for sensitive user metadata.',
        ],
      ),
      const LearningModuleModel(
        id: 'mod_flashcard_consensus',
        title: 'Spaced Recall: CAP Theorem & Distributed Consistency',
        topic: 'Computer Science Core',
        estimatedMinutes: 12,
        format: ContentFormat.flashcards,
        difficulty: ModuleDifficulty.intermediate,
        progress: 0.1,
        isCachedOffline: true,
        summary:
            'Active spaced repetition deck covering partition tolerance, linearizability, Raft leader election, and event-driven consensus.',
        bulletPoints: [
          'Card 1: Consistency vs Availability during network splits.',
          'Card 2: Vector Clocks vs Wall Clocks.',
          'Card 3: Optimistic vs Pessimistic Concurrency control.',
        ],
      ),
      const LearningModuleModel(
        id: 'mod_cram_latency',
        title: 'High-Yield Formula Sprint: Latency Numbers Every Dev Knows',
        topic: 'Systems Performance',
        estimatedMinutes: 15,
        format: ContentFormat.microSummary,
        difficulty: ModuleDifficulty.advanced,
        progress: 0.0,
        isCachedOffline: true,
        summary:
            'Essential orders-of-magnitude latency figures (L1 cache, RAM, NVMe SSD, intra-datacenter RTT, global cross-Atlantic transit).',
        bulletPoints: [
          'L1 cache reference: 0.5 ns vs Main memory: 100 ns (200x).',
          'SSD random read: 16 µs vs HDD seek: 4 ms (250x).',
          'Packet roundtrip California to Netherlands: 150 ms.',
        ],
      ),
      const LearningModuleModel(
        id: 'mod_audio_eq_neuro',
        title: 'Audio Recap: Neurobiology of Focused Attention',
        topic: 'Cognitive Science',
        estimatedMinutes: 10,
        format: ContentFormat.audioTranscript,
        difficulty: ModuleDifficulty.beginner,
        progress: 0.0,
        isCachedOffline: true,
        summary:
            'How ultradian rhythms, dopamine reward loops, and self-reported emotional calibration protect against burnout in engineering.',
        bulletPoints: [
          'The 90-minute ultradian cognitive cycle.',
          'Why self-reflection reduces amygdala hyperactivity.',
          'Camera-free subjective monitoring vs biometric surveillance anxiety.',
        ],
      ),
    ];
  }
}
