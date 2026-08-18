import 'package:flutter/material.dart';
import '../../services/api_service.dart';

class AIChatScreen extends StatefulWidget {
  const AIChatScreen({super.key});

  @override
  State<AIChatScreen> createState() => _AIChatScreenState();
}

class _AIChatScreenState extends State<AIChatScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController controller = TextEditingController();
  final ScrollController scrollController = ScrollController();

  bool isLoading = false;

  late AnimationController pulseController;

  final List<Map<String, dynamic>> messages = [];

  final List<String> suggestions = [
    'Analyze my report',
    'What is Vitamin D?',
    'Healthy diet',
    'Explain my symptoms',
  ];

  @override
  void initState() {
    super.initState();

    pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);

    messages.add({
      'ai': true,
      'text':
          "Hi! I'm your MediMind AI health assistant. Ask me anything about your health, reports, medicines, nutrition, or lab results.",
    });
  }

  @override
  void dispose() {
    controller.dispose();
    scrollController.dispose();
    pulseController.dispose();
    super.dispose();
  }

  // ============================================================
  // SEND MESSAGE
  // ============================================================

  Future<void> sendMessage() async {
    final text = controller.text.trim();

    if (text.isEmpty || isLoading) {
      return;
    }

    setState(() {
      messages.add({'ai': false, 'text': text});

      isLoading = true;
    });

    controller.clear();

    _scrollToBottom();

    try {
      final response = await ApiService.askAI(text);

      if (!mounted) return;

      setState(() {
        messages.add({'ai': true, 'text': response});

        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        messages.add({
          'ai': true,
          'text':
              'I couldn\'t connect to MediMind AI right now.\n\nPlease make sure the backend is running and try again.',
        });

        isLoading = false;
      });
    }

    _scrollToBottom();
  }

  // ============================================================
  // SCROLL
  // ============================================================

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 150), () {
      if (!mounted || !scrollController.hasClients) {
        return;
      }

      scrollController.animateTo(
        scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
      );
    });
  }

  // ============================================================
  // AI AVATAR
  // ============================================================

  Widget _aiAvatar({double size = 44}) {
    return AnimatedBuilder(
      animation: pulseController,
      builder: (context, child) {
        final glow = 0.12 + (pulseController.value * 0.12);

        return Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xff22D3EE), Color(0xff3B82F6), Color(0xff7C3AED)],
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xff22D3EE).withValues(alpha: glow),
                blurRadius: 20,
                spreadRadius: 2,
              ),
            ],
          ),
          child: Icon(
            Icons.auto_awesome_rounded,
            color: Colors.white,
            size: size * 0.48,
          ),
        );
      },
    );
  }

  // ============================================================
  // CLEAN TEXT
  // ============================================================

  String _clean(String text) {
    return text
        .replaceAll('**', '')
        .replaceAll('__', '')
        .replaceAll('###', '')
        .replaceAll('##', '')
        .replaceAll('#', '')
        .replaceAll('`', '')
        .trim();
  }

  // ============================================================
  // DETECT HEADING
  // ============================================================

  bool _isHeading(String line) {
    final value = _clean(line).replaceAll(':', '').trim().toLowerCase();

    const headings = [
      'summary',
      'overview',
      'key points',
      'key point',
      'recommendations',
      'recommendation',
      'what you can do',
      'what to do',
      'next steps',
      'symptoms',
      'causes',
      'possible causes',
      'treatment',
      'prevention',
      'diet',
      'lifestyle',
      'important',
      'conclusion',
      'when to see a doctor',
    ];

    return headings.contains(value);
  }

  // ============================================================
  // AI RESPONSE CONTENT
  // ============================================================

  List<Widget> _buildAIContent(String text) {
    final List<Widget> widgets = [];

    final lines = text
        .replaceAll('\r\n', '\n')
        .replaceAll('\r', '\n')
        .split('\n');

    String paragraph = '';

    void flushParagraph() {
      if (paragraph.trim().isEmpty) {
        paragraph = '';
        return;
      }

      widgets.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 9),
          child: Text(
            _clean(paragraph),
            style: const TextStyle(
              color: Color(0xffD7E2F0),
              fontSize: 14,
              height: 1.48,
            ),
          ),
        ),
      );

      paragraph = '';
    }

    for (final raw in lines) {
      final line = raw.trim();

      if (line.isEmpty) {
        flushParagraph();
        continue;
      }

      // Markdown headings
      if (line.startsWith('#')) {
        flushParagraph();

        widgets.add(_sectionTitle(_clean(line)));

        continue;
      }

      // Bold heading
      if (line.startsWith('**') && line.endsWith('**')) {
        flushParagraph();

        widgets.add(_sectionTitle(_clean(line)));

        continue;
      }

      // Normal known heading
      if (_isHeading(line)) {
        flushParagraph();

        widgets.add(_sectionTitle(_clean(line)));

        continue;
      }

      // Bullet
      if (line.startsWith('•') ||
          line.startsWith('- ') ||
          line.startsWith('* ')) {
        flushParagraph();

        String value;

        if (line.startsWith('•')) {
          value = line.substring(1).trim();
        } else {
          value = line.substring(2).trim();
        }

        widgets.add(_bullet(value));

        continue;
      }

      // Numbered list
      final numbered = RegExp(r'^(\d+)[\.\)]\s+(.*)$').firstMatch(line);

      if (numbered != null) {
        flushParagraph();

        widgets.add(_numbered(numbered.group(1)!, numbered.group(2)!));

        continue;
      }

      // Warning
      if (line.startsWith('⚠️') ||
          line.toLowerCase().startsWith('warning:') ||
          line.toLowerCase().startsWith('important:')) {
        flushParagraph();

        widgets.add(_warning(line));

        continue;
      }

      if (paragraph.isNotEmpty) {
        paragraph += ' ';
      }

      paragraph += line;
    }

    flushParagraph();

    return widgets;
  }

  // ============================================================
  // SECTION TITLE
  // ============================================================

  Widget _sectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 3, bottom: 8),
      child: Row(
        children: [
          Container(
            width: 3,
            height: 17,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(5),
              gradient: const LinearGradient(
                colors: [Color(0xff22D3EE), Color(0xff6366F1)],
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              _clean(text),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14.5,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // BULLET
  // ============================================================

  Widget _bullet(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            margin: const EdgeInsets.only(top: 6),
            width: 6,
            height: 6,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Color(0xff22D3EE),
            ),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              _clean(text),
              style: const TextStyle(
                color: Color(0xffCBD5E1),
                fontSize: 13.5,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // NUMBERED
  // ============================================================

  Widget _numbered(String number, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 23,
            height: 23,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xff3B82F6).withValues(alpha: 0.15),
              border: Border.all(
                color: const Color(0xff60A5FA).withValues(alpha: 0.25),
              ),
            ),
            child: Text(
              number,
              style: const TextStyle(
                color: Color(0xff60A5FA),
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              _clean(text),
              style: const TextStyle(
                color: Color(0xffCBD5E1),
                fontSize: 13.5,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // WARNING
  // ============================================================

  Widget _warning(String text) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 3, bottom: 9),
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: const Color(0xffF59E0B).withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(13),
        border: Border.all(
          color: const Color(0xffF59E0B).withValues(alpha: 0.20),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.warning_amber_rounded,
            color: Color(0xffFBBF24),
            size: 18,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              _clean(text),
              style: const TextStyle(
                color: Color(0xffFDE68A),
                fontSize: 12.5,
                height: 1.45,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // AI RESPONSE CARD
  // ============================================================

  Widget _aiMessage(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _aiAvatar(size: 34),
          const SizedBox(width: 9),
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xff0D2947), Color(0xff071A2D)],
                ),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(8),
                  topRight: Radius.circular(19),
                  bottomLeft: Radius.circular(19),
                  bottomRight: Radius.circular(19),
                ),
                border: Border.all(
                  color: const Color(0xff22D3EE).withValues(alpha: 0.09),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.12),
                    blurRadius: 15,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.auto_awesome_rounded,
                        color: Color(0xff22D3EE),
                        size: 14,
                      ),
                      const SizedBox(width: 6),
                      const Text(
                        'MediMind AI',
                        style: TextStyle(
                          color: Color(0xff67E8F9),
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.7,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 9),
                  ..._buildAIContent(text),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // USER MESSAGE
  // ============================================================

  Widget _userMessage(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Flexible(
            child: Container(
              constraints: const BoxConstraints(maxWidth: 320),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xff2563EB), Color(0xff4338CA)],
                ),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(19),
                  topRight: Radius.circular(19),
                  bottomLeft: Radius.circular(19),
                  bottomRight: Radius.circular(5),
                ),
              ),
              child: Text(
                text,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  height: 1.4,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // THINKING
  // ============================================================

  Widget _thinkingMessage() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _aiAvatar(size: 34),
          const SizedBox(width: 9),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
            decoration: BoxDecoration(
              color: const Color(0xff0B1F3A),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
            ),
            child: const Row(
              children: [
                SizedBox(
                  width: 13,
                  height: 13,
                  child: CircularProgressIndicator(
                    strokeWidth: 1.8,
                    color: Color(0xff22D3EE),
                  ),
                ),
                SizedBox(width: 8),
                Text(
                  'Thinking...',
                  style: TextStyle(
                    color: Color(0xff94A3B8),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // QUICK PROMPT
  // ============================================================

  Widget _prompt(String text, IconData icon) {
    return GestureDetector(
      onTap: () {
        setState(() {
          controller.text = text;
          controller.selection = TextSelection.fromPosition(
            TextPosition(offset: controller.text.length),
          );
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        decoration: BoxDecoration(
          color: const Color(0xff0B1F3A),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: const Color(0xff22D3EE).withValues(alpha: 0.10),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: const Color(0xff22D3EE)),
            const SizedBox(width: 7),
            Text(
              text,
              style: const TextStyle(
                color: Color(0xffCBD5E1),
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // HEADER
  // ============================================================

  Widget _header() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 15),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xff0B1F3A), Color(0xff071426), Color(0xff020617)],
        ),
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(25)),
        border: Border(
          bottom: BorderSide(color: Colors.white.withValues(alpha: 0.06)),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Row(
          children: [
            GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(
                  Icons.arrow_back_rounded,
                  color: Colors.white,
                  size: 20,
                ),
              ),
            ),
            const SizedBox(width: 11),
            _aiAvatar(size: 40),
            const SizedBox(width: 10),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'MediMind AI',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  SizedBox(height: 2),
                  Row(
                    children: [
                      Icon(Icons.circle, size: 6, color: Color(0xff22C55E)),
                      SizedBox(width: 5),
                      Text(
                        'HEALTH ASSISTANT',
                        style: TextStyle(
                          color: Color(0xff67E8F9),
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.7,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // INPUT
  // ============================================================

  Widget _inputArea() {
    return Container(
      padding: const EdgeInsets.fromLTRB(13, 9, 13, 9),
      decoration: BoxDecoration(
        color: const Color(0xff020617),
        border: Border(
          top: BorderSide(color: Colors.white.withValues(alpha: 0.06)),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Container(
              width: 43,
              height: 45,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.045),
                borderRadius: BorderRadius.circular(14),
              ),
              child: IconButton(
                onPressed: isLoading ? null : () {},
                padding: EdgeInsets.zero,
                icon: const Icon(Icons.add_rounded, color: Color(0xff94A3B8)),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Container(
                constraints: const BoxConstraints(
                  minHeight: 45,
                  maxHeight: 115,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xff0B1F3A),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: const Color(0xff22D3EE).withValues(alpha: 0.10),
                  ),
                ),
                child: TextField(
                  controller: controller,
                  minLines: 1,
                  maxLines: 4,
                  textCapitalization: TextCapitalization.sentences,

                  // IMPORTANT:
                  // The text you type is WHITE and visible.
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14.5,
                    fontWeight: FontWeight.w500,
                    height: 1.4,
                  ),

                  cursorColor: const Color(0xff22D3EE),

                  decoration: InputDecoration(
                    hintText: 'Ask MediMind AI...',
                    hintStyle: const TextStyle(
                      color: Color(0xff64748B),
                      fontSize: 13.5,
                    ),
                    filled: true,
                    fillColor: const Color(0xff0B1F3A),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 11,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(
                        color: Color(0xff22D3EE),
                        width: 1,
                      ),
                    ),
                  ),
                  onSubmitted: (_) => sendMessage(),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              width: 45,
              height: 45,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [
                    Color(0xff22D3EE),
                    Color(0xff3B82F6),
                    Color(0xff7C3AED),
                  ],
                ),
              ),
              child: IconButton(
                onPressed: isLoading ? null : sendMessage,
                padding: EdgeInsets.zero,
                icon: Icon(
                  Icons.arrow_upward_rounded,
                  color: isLoading ? Colors.white38 : Colors.white,
                  size: 21,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xff020617),
      resizeToAvoidBottomInset: true,
      body: Column(
        children: [
          _header(),

          // QUICK PROMPTS
          SizedBox(
            height: 55,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(14, 9, 14, 5),
              children: [
                _prompt('Lab Results', Icons.analytics_rounded),
                const SizedBox(width: 7),
                _prompt('Symptoms', Icons.health_and_safety_rounded),
                const SizedBox(width: 7),
                _prompt('Diet', Icons.restaurant_rounded),
                const SizedBox(width: 7),
                _prompt('Medicine', Icons.medication_rounded),
              ],
            ),
          ),

          // CHAT
          Expanded(
            child: ListView.builder(
              controller: scrollController,
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(14, 6, 14, 14),
              itemCount: messages.length + (isLoading ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == messages.length) {
                  return _thinkingMessage();
                }

                final message = messages[index];
                final bool ai = message['ai'] == true;
                final String text = message['text'].toString();

                return ai ? _aiMessage(text) : _userMessage(text);
              },
            ),
          ),

          // INPUT
          _inputArea(),
        ],
      ),
    );
  }
}
