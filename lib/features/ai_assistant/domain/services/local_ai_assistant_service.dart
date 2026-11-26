class ChatMessage {
  final String id;
  final String text;
  final bool isUser;
  final DateTime timestamp;
  final String? matchedTopic;
  final List<String>? relevantBulletPoints;

  const ChatMessage({
    required this.id,
    required this.text,
    required this.isUser,
    required this.timestamp,
    this.matchedTopic,
    this.relevantBulletPoints,
  });
}

/// Offline RAG Knowledge Node
class KnowledgeNode {
  final String topic;
  final List<String> keywords;
  final String directAnswer;
  final List<String> bulletPoints;
  final String? codeExample;

  const KnowledgeNode({
    required this.topic,
    required this.keywords,
    required this.directAnswer,
    required this.bulletPoints,
    this.codeExample,
  });
}

/// Local AI Study Assistant.
/// Performs 100% on-device heuristic retrieval & response synthesis
/// from AdaptIQ's offline curriculum and architecture repository.
class LocalAiAssistantService {
  final List<KnowledgeNode> _knowledgeBase = [
    const KnowledgeNode(
      topic: 'Clean Architecture & Dependency Inversion',
      keywords: ['clean', 'architecture', 'layer', 'presentation', 'domain', 'data', 'usecase', 'dependency', 'inversion', 'uncle', 'bob'],
      directAnswer: 'Clean Architecture divides software into concentric layers with a strict Dependency Rule: source code dependencies must point exclusively inward towards high-level policy.',
      bulletPoints: [
        '1. Domain Layer (Center): Pure Entities, Repository Interfaces, and UseCases. Zero Flutter or external package dependencies.',
        '2. Data Layer: Implements Domain repository interfaces, manages local Hive/SQLite databases and network adapters.',
        '3. Presentation Layer (Outer): Flutter Widgets, ChangeNotifier/BLoC State Management, observing UseCase results.',
        'Dependency Inversion: High-level business logic does not depend on low-level database drivers; both depend on abstract contracts.',
      ],
      codeExample: '''// UseCase Contract
abstract class UseCase<T, Params> {
  Future<Result<T>> call(Params params);
}

// Domain Entity
class StudySession {
  final String id;
  final Duration duration;
  const StudySession({required this.id, required this.duration});
}''',
    ),
    const KnowledgeNode(
      topic: 'CAP Theorem & Distributed Consensus',
      keywords: ['cap', 'theorem', 'consensus', 'raft', 'paxos', 'partition', 'consistency', 'availability', 'tolerance', 'leader', 'election'],
      directAnswer: 'The CAP Theorem proves that a distributed data store can simultaneously provide at most two out of three guarantees: Consistency (C), Availability (A), and Partition Tolerance (P).',
      bulletPoints: [
        'Consistency (CP): Every read receives the most recent write or returns an error (e.g. Google Spanner, etcd).',
        'Availability (AP): Every non-failing node returns a reasonable response, but might return stale data (e.g. Cassandra, DynamoDB).',
        'Partition Tolerance (P): Mandatory in distributed networks because network cable cuts and packet drops are inevitable.',
        'Raft Consensus: Leader-based algorithm requiring a majority Quorum (N/2 + 1) to commit state transitions.',
      ],
      codeExample: '''// Raft Quorum Calculation
bool isQuorumAchieved(int totalNodes, int respondingNodes) {
  final requiredQuorum = (totalNodes ~/ 2) + 1;
  return respondingNodes >= requiredQuorum;
}''',
    ),
    const KnowledgeNode(
      topic: 'Computer System Latency Numbers',
      keywords: ['latency', 'numbers', 'cache', 'memory', 'l1', 'l2', 'ssd', 'hdd', 'network', 'datacenter', 'speed', 'nanosecond'],
      directAnswer: 'Every systems architect must know fundamental latency orders of magnitude to design scalable software without bottlenecking on I/O.',
      bulletPoints: [
        'L1 Cache Reference: 0.5 ns (Light travels 15 cm)',
        'Branch Mispredict: 5 ns',
        'L2 Cache Reference: 7 ns (14x slower than L1)',
        'Main RAM Reference: 100 ns (200x slower than L1)',
        'Snappy 1KB Compression: 2,000 ns (2 µs)',
        'SSD Random Read: 16,000 ns (16 µs)',
        'Same Datacenter Roundtrip: 500,000 ns (0.5 ms)',
        'Disk Seek (Mechanical HDD): 10,000,000 ns (10 ms - 100,000x slower than RAM)',
      ],
      codeExample: '''// In-memory cache vs Disk lookup speedup:
// In-memory (100ns) is ~160x faster than NVMe SSD (16µs)
// and ~100,000x faster than Spinning Disk (10ms).''',
    ),
    const KnowledgeNode(
      topic: 'SM-2 Spaced Repetition Algorithm',
      keywords: ['sm2', 'spaced', 'repetition', 'supermemo', 'flashcard', 'interval', 'ease', 'factor', 'retention', 'memory'],
      directAnswer: 'SuperMemo SM-2 is a cognitive scheduling algorithm that predicts optimal review intervals to achieve maximum long-term memory consolidation with minimal study sessions.',
      bulletPoints: [
        'Ease Factor (EF): Starts at 2.5, adjusts dynamically based on recall quality rating (0-5), with a minimum bound of 1.3.',
        'Quality >= 3 (Success): Repetition count increases, next interval is computed as Interval(n) = Interval(n-1) * EF.',
        'Quality < 3 (Failure): Repetition resets to 0 and review is forced for the next consecutive day (Interval = 1).',
      ],
      codeExample: '''// SM-2 Ease Factor Adjustment Formula
double updateEaseFactor(double ef, int q) {
  final newEf = ef + (0.1 - (5 - q) * (0.08 + (5 - q) * 0.02));
  return math.max(1.3, newEf);
}''',
    ),
    const KnowledgeNode(
      topic: 'Zero-Biometric Local Privacy & Hive Storage',
      keywords: ['privacy', 'zero', 'biometric', 'hive', 'aes', 'encryption', 'vault', 'telemetry', 'offline', 'security', 'airgap'],
      directAnswer: 'AdaptIQ operates with an Air-Gapped Architectural Philosophy: no biometric templates, telemetry trackers, or cloud sync databases are bundled in the binary.',
      bulletPoints: [
        'All reflections, circadian context, and deadlines live exclusively inside local Hive binary boxes.',
        'Sensors (Camera, Microphone, GPS) are guaranteed 0% usage and are never requested.',
        'AES-256 binary encryption protects local disk boxes from unauthorized physical reads.',
      ],
      codeExample: '''// Encrypted Hive Box Initialization
final cipher = HiveAesCipher(secure256BitKey);
final box = await Hive.openBox('adaptiq_vault', encryptionCipher: cipher);''',
    ),
  ];

  ChatMessage answerQuery(String userQuery) => processQuery(userQuery);

  ChatMessage processQuery(String userQuery) {
    final clean = userQuery.toLowerCase().trim();
    final queryTokens = clean.split(RegExp(r'\s+')).map((t) => t.replaceAll(RegExp(r'[^a-z0-9]'), '')).where((t) => t.length > 2).toSet();

    KnowledgeNode? bestNode;
    double highestScore = 0;

    for (final node in _knowledgeBase) {
      double score = 0;
      for (final token in queryTokens) {
        for (final kw in node.keywords) {
          if (token == kw) {
            score += 3.0; // exact keyword match
          } else if (kw.contains(token) || token.contains(kw)) {
            score += 1.0; // partial match
          }
        }
      }
      if (score > highestScore) {
        highestScore = score;
        bestNode = node;
      }
    }

    if (bestNode != null && highestScore >= 2.0) {
      final buffer = StringBuffer();
      buffer.writeln(bestNode.directAnswer);
      buffer.writeln();
      buffer.writeln('Key Architecture Principles:');
      for (final bp in bestNode.bulletPoints) {
        buffer.writeln('• $bp');
      }
      if (bestNode.codeExample != null) {
        buffer.writeln();
        buffer.writeln('Code Pattern:');
        buffer.writeln(bestNode.codeExample);
      }

      return ChatMessage(
        id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
        text: buffer.toString().trim(),
        isUser: false,
        timestamp: DateTime.now(),
        matchedTopic: bestNode.topic,
        relevantBulletPoints: bestNode.bulletPoints,
      );
    }

    // Default intelligent fallback synthesis
    return ChatMessage(
      id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
      text: 'I parsed your query: "$userQuery".\n\n'
          'As AdaptIQ\'s 100% Offline AI Study Assistant, I specialize in:\n'
          '1. Clean Architecture (Domain, UseCases, Repositories)\n'
          '2. Distributed Systems & CAP Theorem Consensus\n'
          '3. System Latency Numbers & Memory Hierarchies\n'
          '4. SM-2 Spaced Repetition & Cognitive Pacing\n'
          '5. Zero-Cloud Local Hive Storage & AES-256 Security\n\n'
          'Try asking: "Explain Clean Architecture layers", "What is CAP theorem?", or "What are system latency numbers?"',
      isUser: false,
      timestamp: DateTime.now(),
      matchedTopic: 'General Architecture Guidance',
    );
  }
}
