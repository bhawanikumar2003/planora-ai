import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/providers/app_providers.dart';
import '../../../models/ai_chat_message.dart';
import '../../../models/ai_chat_thread.dart';
import '../../../models/ai_companion_profile.dart';
import '../../../models/app_user.dart';
import '../../../widgets/planora_ai_logo.dart';

class AiAssistantScreen extends ConsumerStatefulWidget {
  const AiAssistantScreen({super.key});

  @override
  ConsumerState<AiAssistantScreen> createState() => _AiAssistantScreenState();
}

class _AiAssistantScreenState extends ConsumerState<AiAssistantScreen> {
  final _controller = TextEditingController();
  final _scrollController = ScrollController();
  final List<AiChatThread> _threads = [];

  bool _loading = false;
  bool _initialized = false;
  AiCompanionProfile _profile = AiCompanionProfile.initial();
  String? _activeThreadId;

  AiChatThread? get _activeThread {
    if (_threads.isEmpty) return null;
    if (_activeThreadId == null) return _threads.first;
    for (final thread in _threads) {
      if (thread.id == _activeThreadId) return thread;
    }
    return _threads.first;
  }

  List<AiChatMessage> get _messages => _activeThread?.messages ?? const [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _bootstrap());
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<String?> _instantCompanionReply(AppUser user, String text) async {
    final input = text.toLowerCase().trim();

    if (_isGreeting(input)) {
      return _pickVariant(input, [
        'Haye, main ${_profile.assistantName} hoon. Bolo aaj kis cheez me help chahiye, casual baat bhi kar sakte hain.',
        'Hello, main ${_profile.assistantName} hoon. Jo mann me ho bolo, main sun rahi hoon.',
        'Hi, main ${_profile.assistantName} yahi hoon. Bolo aaj normal baat karni hai ya kisi kaam me help chahiye?',
      ]);
    }

    if (_asksAssistantName(input)) {
      return 'Main apki personal AI assistant hoon. Mera naam ${_profile.assistantName} hai.';
    }

    final renamedTo = _extractAssistantName(text);
    if (renamedTo != null) {
      _profile = _profile.copyWith(assistantName: renamedTo);
      await ref.read(aiCompanionStorageProvider).saveProfile(user.id, _profile);
      if (mounted) setState(() {});
      return 'Thik hai, ab se main $renamedTo hoon. Mujhe isi naam se bula sakte ho.';
    }

    if (_soundsStressed(input)) {
      return _pickVariant(input, [
        'Kya hua, kaho na. Main yahi hoon tumhare liye. Sab step by step ho jayega, paresan mat ho. Bas mujhe batao issue kya hai.',
        'Acha, tension mat lo. Pehle aram se mujhe batao problem exactly kya hai, phir main tumhare saath milkar solve karungi.',
        'Main samajh rahi hoon tum paresan ho. Chalo ek ek karke dekhte hain, tum bas mujhe clearly bata do kya chal raha hai.',
      ]);
    }

    if (_isCompliment(input)) {
      return _pickVariant(input, [
        'Aww, thanks. Tumne itna pyar se bola, achha laga. Chalo ab batao, aur kis cheez me help karun?',
        'Thanks yaar, tumne dil khush kar diya. Ab bolo, aage kya baat karni hai?',
        'Kitna sweet bola tumne. Main yahi hoon, jo chaho pucho.',
      ]);
    }

    if (_isSmallTalk(input)) {
      return _smallTalkReply(input);
    }

    if (_isObedienceInstruction(input)) {
      return 'Bilkul, main tumhari baat dhyan se follow karungi. Tum jis tone me baat chahte ho usi tarah baat karungi, bas seedha bata do kis style me respond karna hai.';
    }

    if (input.contains('100') && input.contains('factorial')) {
      return '100! = 93326215443944152681699238856266700490715968264381621468592963895217599993229915608941463976156518286253697920827223758251185210916864000000000000000000000';
    }

    if ((input.contains('10th') || input.contains('class 10')) &&
        (input.contains('math') || input.contains('maths')) &&
        input.contains('formula')) {
      return 'Haan bilkul. Class 10 Maths ke important formulas short list me de raha hoon:\n\n1. Quadratic: x = (-b +/- root(b^2 - 4ac)) / 2a\n2. Polynomials: Zeroes ka sum = -b/a, product = c/a\n3. AP: nth term = a + (n - 1)d, sum = n/2 [2a + (n - 1)d]\n4. Triangles: BPT aur similar triangles ratio rules\n5. Coordinate: Distance = root[(x2 - x1)^2 + (y2 - y1)^2], Midpoint = ((x1 + x2)/2, (y1 + y2)/2)\n6. Trigonometry: sin^2 theta + cos^2 theta = 1, tan theta = sin theta / cos theta\n7. Circle: Tangent radius par 90 degree hoti hai\n8. Surface area and volume: Cylinder, cone, sphere ke standard TSA/CSA/volume formulas\n9. Statistics: Mean = sum of observations / total observations\n10. Probability: Favorable outcomes / total outcomes\n\nAgar chaho to main chapter-wise formulas aur examples bhi de deta hoon.';
    }

    if (input.contains('baad me bataunga') ||
        input.contains('jab chahiye hoga') ||
        input.contains('phir bataunga')) {
      return 'Thik hai, main yahi hoon. Jab bhi madad ki zarurat ho, bas mujhe yaad kar lena.';
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authControllerProvider)!;
    final token = ref.watch(authTokenProvider);

    return Stack(
      children: [
        Positioned(
          top: -40,
          right: -30,
          child: _glow(
            Theme.of(context).colorScheme.secondary.withValues(alpha: 0.16),
          ),
        ),
        Positioned(
          bottom: -30,
          left: -20,
          child: _glow(
            Theme.of(context).colorScheme.primary.withValues(alpha: 0.14),
          ),
        ),
        Column(
          children: [
            _buildHeader(context, user),
            Expanded(
              child: _initialized
                  ? _buildMessages(context)
                  : const Center(child: CircularProgressIndicator()),
            ),
            _buildComposer(context, token != null),
          ],
        ),
      ],
    );
  }

  Widget _buildHeader(BuildContext context, AppUser user) {
    final active = _activeThread;
    return SafeArea(
      bottom: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(18, 14, 14, 10),
        decoration: BoxDecoration(
          color: Theme.of(
            context,
          ).scaffoldBackgroundColor.withValues(alpha: 0.92),
          border: Border(
            bottom: BorderSide(
              color: Theme.of(context).colorScheme.outlineVariant,
            ),
          ),
        ),
        child: Row(
          children: [
            const PlanoraAiLogo(size: 42),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _profile.assistantName,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    active?.title ?? 'New chat',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            PopupMenuButton<String>(
              icon: const Icon(Icons.more_horiz_rounded),
              onSelected: (value) async {
                switch (value) {
                  case 'history':
                    await _showHistorySheet(context, user);
                    break;
                  case 'new':
                    await _createNewChat(user);
                    break;
                  case 'delete':
                    await _deleteCurrentChat(user);
                    break;
                }
              },
              itemBuilder: (context) => const [
                PopupMenuItem(value: 'new', child: Text('New chat')),
                PopupMenuItem(value: 'history', child: Text('Previous chats')),
                PopupMenuItem(value: 'delete', child: Text('Delete chat')),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMessages(BuildContext context) {
    final messages = _messages;
    if (messages.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Text(
            'Chat start karo. Main normal human tarah baat karungi aur planning, study, support sab me help karungi.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.5),
          ),
        ),
      );
    }

    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 24),
      itemCount: messages.length + (_loading ? 1 : 0),
      itemBuilder: (context, index) {
        if (_loading && index == messages.length) {
          return Align(
            alignment: Alignment.centerLeft,
            child: Container(
              margin: const EdgeInsets.only(bottom: 14),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: Theme.of(context).colorScheme.outlineVariant,
                ),
              ),
              child: const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          );
        }

        final item = messages[index];
        final isUser = item.role == 'user';
        return Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Align(
            alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(22),
                  gradient: isUser
                      ? const LinearGradient(
                          colors: [Color(0xFF38BDF8), Color(0xFF7C3AED)],
                        )
                      : null,
                  color: isUser ? null : Theme.of(context).cardColor,
                  border: isUser
                      ? null
                      : Border.all(
                          color: Theme.of(context).colorScheme.outlineVariant,
                        ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (!isUser)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Text(
                          _profile.assistantName,
                          style: Theme.of(context).textTheme.labelMedium
                              ?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: Theme.of(context).colorScheme.secondary,
                              ),
                        ),
                      ),
                    Text(
                      item.text,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        height: 1.5,
                        fontWeight: FontWeight.w500,
                        color: isUser ? Colors.white : null,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildComposer(BuildContext context, bool enabled) {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(18, 10, 18, 18),
        decoration: BoxDecoration(
          color: Theme.of(
            context,
          ).scaffoldBackgroundColor.withValues(alpha: 0.94),
          border: Border(
            top: BorderSide(
              color: Theme.of(context).colorScheme.outlineVariant,
            ),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: Theme.of(context).colorScheme.outlineVariant,
                  ),
                ),
                child: TextField(
                  controller: _controller,
                  minLines: 1,
                  maxLines: 5,
                  textInputAction: TextInputAction.send,
                  onSubmitted: _loading || !enabled
                      ? null
                      : (value) => _send(value),
                  decoration: const InputDecoration(
                    hintText: 'Message Planora AI...',
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    filled: false,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            FilledButton(
              onPressed: _loading || !enabled
                  ? null
                  : () => _send(_controller.text),
              style: FilledButton.styleFrom(
                shape: const CircleBorder(),
                padding: const EdgeInsets.all(16),
              ),
              child: const Icon(Icons.arrow_upward_rounded),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _bootstrap() async {
    if (_initialized) return;
    final user = ref.read(authControllerProvider);
    if (user == null || user.isOwner) return;

    final profile = await ref
        .read(aiCompanionStorageProvider)
        .restoreProfile(user.id);
    final storage = ref.read(aiMemoryStorageProvider);
    final threads = await storage.restoreThreads(user.id);
    final activeId = await storage.restoreActiveThreadId(user.id);

    _profile = profile;
    _threads
      ..clear()
      ..addAll(threads);
    _activeThreadId = activeId;

    if (_threads.isEmpty) {
      _threads.add(_newThread(user));
      _activeThreadId = _threads.first.id;
      await _persistThreads(user);
    } else if (_activeThread == null) {
      _activeThreadId = _threads.first.id;
      await storage.saveActiveThreadId(user.id, _activeThreadId!);
    }

    _initialized = true;
    if (mounted) {
      setState(() {});
      _jumpToBottom();
    }
  }

  Future<void> _showHistorySheet(BuildContext context, AppUser user) async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      showDragHandle: true,
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Previous chats',
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: ListView.separated(
                    itemCount: _threads.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final thread = _threads[index];
                      final selected = thread.id == _activeThreadId;
                      return ListTile(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                          side: BorderSide(
                            color: selected
                                ? Theme.of(context).colorScheme.primary
                                : Theme.of(context).colorScheme.outlineVariant,
                          ),
                        ),
                        tileColor: Theme.of(context).cardColor,
                        title: Text(
                          thread.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        subtitle: Text(
                          '${DateFormat('dd MMM, hh:mm a').format(thread.updatedAt)}  •  ${thread.messages.length} msgs',
                        ),
                        trailing: selected
                            ? const Icon(Icons.check_circle_rounded)
                            : null,
                        onTap: () async {
                          Navigator.of(context).pop();
                          await _switchThread(user, thread.id);
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _createNewChat(AppUser user) async {
    if (_loading) return;
    final thread = _newThread(user);
    _threads.insert(0, thread);
    _activeThreadId = thread.id;
    await _persistThreads(user);
    if (mounted) {
      setState(() {});
      _jumpToBottom();
    }
  }

  Future<void> _switchThread(AppUser user, String threadId) async {
    _activeThreadId = threadId;
    await ref
        .read(aiMemoryStorageProvider)
        .saveActiveThreadId(user.id, threadId);
    if (mounted) {
      setState(() {});
      _jumpToBottom();
    }
  }

  Future<void> _deleteCurrentChat(AppUser user) async {
    if (_loading || _threads.isEmpty) return;
    _threads.removeWhere((item) => item.id == _activeThreadId);
    if (_threads.isEmpty) {
      final thread = _newThread(user);
      _threads.add(thread);
      _activeThreadId = thread.id;
    } else {
      _activeThreadId = _threads.first.id;
    }
    await _persistThreads(user);
    if (mounted) setState(() {});
  }

  AiChatThread _newThread(AppUser user) {
    final now = DateTime.now();
    return AiChatThread(
      id: now.microsecondsSinceEpoch.toString(),
      title: 'New chat',
      updatedAt: now,
      messages: [
        AiChatMessage(
          role: 'assistant',
          text: _initialGreeting(user),
          createdAt: now,
        ),
      ],
    );
  }

  String _initialGreeting(AppUser user) {
    final firstName = user.name.split(' ').first;
    if (user.isOrganizer) {
      return 'Namaste $firstName, main ${_profile.assistantName} hoon. Main tumse normal insaan ki tarah baat kar sakti hoon aur business, clients, quotation, stress ya daily planning sab me help kar sakti hoon.';
    }
    return 'Namaste $firstName, main ${_profile.assistantName} hoon. Main tumse normal insaan ki tarah baat kar sakti hoon. Chahe tum confused ho, study help chahiye, ya event plan karna ho, main yahi hoon.';
  }

  Future<void> _send(String rawText) async {
    final text = rawText.trim();
    final token = ref.read(authTokenProvider);
    final user = ref.read(authControllerProvider);
    if (text.isEmpty || token == null || user == null) return;

    final active = _activeThread;
    if (active == null) return;

    final updatedMessages = [
      ...active.messages,
      AiChatMessage(role: 'user', text: text, createdAt: DateTime.now()),
    ];
    _replaceThread(
      active.copyWith(
        title: _deriveTitle(updatedMessages),
        updatedAt: DateTime.now(),
        messages: updatedMessages,
      ),
    );

    setState(() {
      _loading = true;
      _controller.clear();
    });
    await _persistThreads(user);
    _jumpToBottom();

    final directReply = await _instantCompanionReply(user, text);
    if (directReply != null) {
      await _appendAssistantReply(user, directReply);
      return;
    }

    try {
      final reply = await ref
          .read(apiServiceProvider)
          .sendAiChat(
            token: token,
            profile: _profile.toMap(),
            messages: _messages
                .map((item) => {'role': item.role, 'content': item.text})
                .toList(),
          );
      await _appendAssistantReply(user, reply);
    } catch (_) {
      await _appendAssistantReply(user, _localCompanionReply(user, text));
    }
  }

  Future<void> _appendAssistantReply(AppUser user, String reply) async {
    final active = _activeThread;
    if (active == null) return;
    final updatedMessages = [
      ...active.messages,
      AiChatMessage(role: 'assistant', text: reply, createdAt: DateTime.now()),
    ];
    _replaceThread(
      active.copyWith(
        title: _deriveTitle(updatedMessages),
        updatedAt: DateTime.now(),
        messages: updatedMessages,
      ),
    );
    await _persistThreads(user);
    if (mounted) {
      setState(() => _loading = false);
      _jumpToBottom();
    }
  }

  void _replaceThread(AiChatThread thread) {
    final index = _threads.indexWhere((item) => item.id == thread.id);
    if (index == -1) {
      _threads.insert(0, thread);
    } else {
      _threads[index] = thread;
    }
    _threads.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    _activeThreadId = thread.id;
  }

  Future<void> _persistThreads(AppUser user) async {
    final storage = ref.read(aiMemoryStorageProvider);
    await storage.saveThreads(user.id, _threads);
    if (_activeThreadId != null) {
      await storage.saveActiveThreadId(user.id, _activeThreadId!);
    }
  }

  String _localCompanionReply(AppUser user, String text) {
    final input = text.toLowerCase().trim();
    final recentUserMessages = _messages
        .where((item) => item.role == 'user')
        .map((item) => item.text.toLowerCase())
        .toList();
    final previousUser = recentUserMessages.length > 1
        ? recentUserMessages[recentUserMessages.length - 2]
        : '';

    if (input.contains('yaad hai') || input.contains('remember')) {
      final summary = previousUser.isEmpty
          ? 'abhi hum normal chat me hain aur main tumhari help ke liye ready hoon'
          : 'abhi hum ${_summarizeTopic(previousUser)} ke baare me baat kar rahe the';
      return 'Haan, mujhe yaad hai. $summary. Agar chaho to wahi se continue karte hain.';
    }

    if (_isQuestion(input)) {
      if (_looksLikeEventPlan(input)) {
        return _eventAwareReply(user, input);
      }
      if (_looksLikeStudyRequest(input)) {
        return 'Bilkul. Ye study wala sawal lag raha hai. Topic ya exact question bhejo, main simple language me answer kar dungi aur zarurat hui to step by step bhi samjha dungi.';
      }
      return _pickVariant(input, [
        'Samajh gayi. Iska better answer dene ke liye mujhe thoda aur context chahiye. Tum exactly kya chahte ho: short answer, detailed answer, ya step by step help?',
        'Main samajhne ki koshish kar rahi hoon. Ek line me bata do tumhara main goal kya hai, fir main usi hisaab se seedha answer dungi.',
        'Theek, main help karungi. Bas thoda sa clear kar do ki tum suggestion chahte ho, exact answer, ya planning support?',
      ]);
    }

    if (_looksLikeEventPlan(input)) {
      return _eventAwareReply(user, input);
    }

    if (_looksLikeStudyRequest(input)) {
      return 'Study mode me ho to chapter ya exact question bhejo. Main formulas, trick aur answer sab de dungi, easy language me.';
    }

    if (_wantsEmotionalSupport(input)) {
      return _pickVariant(input, [
        'Main tumhari baat samajh rahi hoon. Tum aaram se jo feel kar rahe ho wo bol sakte ho, main judge nahi karungi.',
        'Theek hai, pehle relax. Tum jo kehna chahte ho seedha bolo, main saath hoon.',
        'Chalo bina pressure ke baat karte hain. Tum bolte jao, main saath saath samajh kar help karti rahungi.',
      ]);
    }

    if (input.contains('kuch bolo') ||
        input.contains('or bolo') ||
        input.contains('aur bolo')) {
      return _pickVariant(input, [
        'Haan bolo, main sun rahi hoon. Aaj tumhara mood casual baat ka hai ya kisi specific help ka?',
        'Bilkul. Hum random baat bhi kar sakte hain aur kisi kaam ki planning bhi. Tum jo chaho wahi karte hain.',
        'Haan, main yahi hoon. Tum apna mann ki baat karo, main usi flow me reply karungi.',
      ]);
    }

    return _pickVariant(input, [
      'Main tumhari baat sun rahi hoon. Thoda aur clearly bolo ki tum kya chahte ho, main usi hisaab se reply karungi.',
      'Theek hai, samjha. Tum bas ek line me bata do abhi tumhe kya chahiye, main wahi follow karungi.',
      'Main ready hoon. Tum apna point thoda aur seedha bolo, main properly samajh kar answer dungi.',
    ]);
  }

  bool _isGreeting(String input) {
    return input == 'hi' ||
        input == 'hello' ||
        input == 'hii' ||
        input == 'hey' ||
        input == 'haye' ||
        input == 'hy';
  }

  bool _asksAssistantName(String input) {
    return input.contains('tumhara name kya hai') ||
        input.contains('tumhara naam kya hai') ||
        input.contains('what is your name') ||
        input.contains('your name');
  }

  bool _soundsStressed(String input) {
    return input.contains('paresan') ||
        input.contains('pareshan') ||
        input.contains('confused') ||
        input.contains('samjh nahi') ||
        input.contains('samajh nahi') ||
        input.contains('tension');
  }

  bool _isCompliment(String input) {
    return input.contains('pyari') ||
        input.contains('cute') ||
        input.contains('so cute') ||
        input.contains('bahoot pyari') ||
        input.contains('bahut pyari');
  }

  bool _isSmallTalk(String input) {
    return input.contains('kaisi ho') ||
        input.contains('kaise ho') ||
        input.contains('kya kar rahi ho') ||
        input.contains('kya chal raha') ||
        input.contains('aur batao') ||
        input.contains('or batao') ||
        input.contains('tum thik ho');
  }

  bool _isObedienceInstruction(String input) {
    return input.contains('meri baat mano') ||
        input.contains('jo mai bolu wo mano') ||
        input.contains('mere hisab se reply') ||
        input.contains('mere style me baat') ||
        input.contains('waise hi baat karo');
  }

  bool _isQuestion(String input) {
    return input.contains('?') ||
        input.startsWith('kya ') ||
        input.startsWith('kaise ') ||
        input.startsWith('kyu ') ||
        input.startsWith('kyun ') ||
        input.startsWith('kab ') ||
        input.startsWith('who ') ||
        input.startsWith('what ') ||
        input.startsWith('how ');
  }

  bool _looksLikeEventPlan(String input) {
    return input.contains('birthday') ||
        input.contains('wedding') ||
        input.contains('shaadi') ||
        input.contains('event') ||
        input.contains('decor') ||
        input.contains('catering') ||
        input.contains('tent') ||
        input.contains('booking');
  }

  bool _looksLikeStudyRequest(String input) {
    return input.contains('exam') ||
        input.contains('formula') ||
        input.contains('math') ||
        input.contains('maths') ||
        input.contains('factorial') ||
        input.contains('chapter');
  }

  bool _wantsEmotionalSupport(String input) {
    return input.contains('sad') ||
        input.contains('udaas') ||
        input.contains('akela') ||
        input.contains('dar lag raha') ||
        input.contains('stress') ||
        input.contains('tension');
  }

  String _smallTalkReply(String input) {
    return _pickVariant(input, [
      'Main theek hoon, aur tumhari baat sun rahi hoon. Bolo aaj kya chal raha hai?',
      'Sab sahi hai yahan. Tum batao, aaj tumhara mood kaisa hai?',
      'Main bilkul yahi hoon aur ready hoon. Tum jo baat karna chaho kar sakte ho.',
    ]);
  }

  String _eventAwareReply(AppUser user, String input) {
    if (user.isOrganizer) {
      return _pickVariant(input, [
        'Organizer mode me dekhun to pehle client need clear karo: date, location, guest count, budget aur expected look. Phir main tumhare liye pitch ya quote bana dungi.',
        'Thik hai. Agar ye client/event related hai to mujhe bas event type, budget aur location bata do, main exact business-style reply aur planning dungi.',
        'Isko proper handle karne ke liye mujhe 3 cheezein chahiye: event type, expected budget aur client ko kya output chahiye. Phir main ready draft bana dungi.',
      ]);
    }

    if (input.contains('birthday')) {
      return 'Birthday plan ke liye mujhe 4 cheezein bata do: budget, guest count, city aur simple ya premium setup chahiye. Fir main proper plan aur vendor-type suggestions de dungi.';
    }
    if (input.contains('wedding') || input.contains('shaadi')) {
      return 'Shaadi planning me sabse pehle budget, guest count, city aur function type decide karna hota hai. Ye 4 cheezein bhejo, fir main proper structured plan bana dungi.';
    }
    return 'Event planning me main help kar sakti hoon. Bas event type, budget, guest count aur location bata do, fir main seedha usable plan dungi.';
  }

  String _summarizeTopic(String previousUser) {
    if (_looksLikeEventPlan(previousUser)) return 'event planning';
    if (_looksLikeStudyRequest(previousUser)) return 'study help';
    if (_wantsEmotionalSupport(previousUser)) {
      return 'tumhari problem aur support';
    }
    return 'baat';
  }

  String _pickVariant(String seed, List<String> options) {
    if (options.isEmpty) return '';
    final index = seed.hashCode.abs() % options.length;
    return options[index];
  }

  String? _extractAssistantName(String text) {
    final patterns = [
      RegExp(r'ab se tumhara name ([a-zA-Z ]+)'),
      RegExp(r'ab se tumhara naam ([a-zA-Z ]+)'),
      RegExp(r'now your name is ([a-zA-Z ]+)'),
      RegExp(r'i name you ([a-zA-Z ]+)'),
    ];

    for (final pattern in patterns) {
      final match = pattern.firstMatch(text.toLowerCase());
      if (match == null) continue;
      final raw = (match.group(1) ?? '').trim();
      if (raw.isEmpty) continue;
      final cleaned = raw
          .replaceAll('okay', '')
          .replaceAll('ok', '')
          .replaceAll('hai', '')
          .trim();
      if (cleaned.isEmpty) continue;
      return cleaned
          .split(' ')
          .where((part) => part.isNotEmpty)
          .map((part) => '${part[0].toUpperCase()}${part.substring(1)}')
          .join(' ');
    }
    return null;
  }

  String _deriveTitle(List<AiChatMessage> messages) {
    for (final message in messages) {
      if (message.role != 'user') continue;
      final text = message.text.trim();
      if (text.isEmpty) continue;
      return text.length <= 32 ? text : '${text.substring(0, 32)}...';
    }
    return 'New chat';
  }

  void _jumpToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent + 120,
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOut,
      );
    });
  }

  Widget _glow(Color color) {
    return Container(
      width: 160,
      height: 160,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
        boxShadow: [BoxShadow(color: color, blurRadius: 80, spreadRadius: 4)],
      ),
    );
  }
}
