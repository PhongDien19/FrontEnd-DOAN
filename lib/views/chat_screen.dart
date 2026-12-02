import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../utils/app_colors.dart';
import '../utils/responsive.dart';
import '../viewmodels/chat_viewmodel.dart';

class ChatScreen extends StatefulWidget {
  final Map<String, dynamic>? initialContext;

  const ChatScreen({super.key, this.initialContext});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _textController = TextEditingController();
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ChatViewModel>().initializeChat(widget.initialContext);
    });
  }

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _onSendMessage(ChatViewModel vm, String text) {
    if (text.trim().isEmpty) return;
    vm.sendMessage(text);
    _textController.clear();
    _scrollToBottom();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0.5,
        shadowColor: Colors.black12,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: AppColors.textPrimary,
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          children: [
            Container(
              padding: EdgeInsets.all(Responsive.s(context, 8)),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primary.withValues(alpha: 0.2),
              ),
              child: Icon(
                Icons.support_agent_rounded,
                color: AppColors.primaryDark,
                size: Responsive.s(context, 20),
              ),
            ),
            SizedBox(width: Responsive.s(context, 10)),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Cố Vấn Hướng Nghiệp AI',
                  style: TextStyle(
                    fontSize: Responsive.font(context, 15),
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                Row(
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.success,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      'Trực tuyến • Hỗ trợ 24/7',
                      style: TextStyle(
                        fontSize: Responsive.font(context, 11),
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: Responsive.contentMaxWidth(context),
          ),
          child: Consumer<ChatViewModel>(
            builder: (context, vm, child) {
              return Column(
                children: [
                  Expanded(
                    child: ListView.builder(
                      controller: _scrollController,
                      padding: EdgeInsets.symmetric(
                        horizontal: Responsive.s(context, 16),
                        vertical: Responsive.s(context, 16),
                      ),
                      itemCount: vm.messages.length,
                      itemBuilder: (context, index) {
                        final msg = vm.messages[index];
                        final isLast = index == vm.messages.length - 1;
                        return _buildChatBubble(vm, msg, isLast: isLast);
                      },
                    ),
                  ),
                  if (vm.isLoading)
                    Padding(
                      padding: EdgeInsets.symmetric(
                        vertical: Responsive.s(context, 8),
                        horizontal: Responsive.s(context, 20),
                      ),
                      child: Row(
                        children: [
                          const SizedBox(
                            width: 15,
                            height: 15,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                AppColors.primaryDark,
                              ),
                            ),
                          ),
                          SizedBox(width: Responsive.s(context, 10)),
                          Text(
                            'AI đang tổng hợp câu trả lời...',
                            style: TextStyle(
                              fontSize: Responsive.font(context, 12),
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  Container(
                    padding: EdgeInsets.fromLTRB(
                      Responsive.s(context, 14),
                      Responsive.s(context, 10),
                      Responsive.s(context, 14),
                      Responsive.s(context, 12),
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border(top: BorderSide(color: AppColors.border)),
                    ),
                    child: SafeArea(
                      top: false,
                      child: Row(
                        children: [
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF3F4F6),
                                borderRadius: BorderRadius.circular(24),
                              ),
                              child: TextField(
                                controller: _textController,
                                style: const TextStyle(
                                  color: AppColors.textPrimary,
                                  fontSize: 13.5,
                                ),
                                decoration: const InputDecoration(
                                  hintText: 'Nhập câu hỏi của bạn...',
                                  hintStyle: TextStyle(
                                    color: AppColors.textHint,
                                    fontSize: 13,
                                  ),
                                  border: InputBorder.none,
                                ),
                                onSubmitted: (txt) => _onSendMessage(vm, txt),
                              ),
                            ),
                          ),
                          SizedBox(width: Responsive.s(context, 10)),
                          Material(
                            color: AppColors.primary,
                            shape: const CircleBorder(),
                            child: InkWell(
                              customBorder: const CircleBorder(),
                              onTap: () =>
                                  _onSendMessage(vm, _textController.text),
                              child: Padding(
                                padding: EdgeInsets.all(
                                  Responsive.s(context, 12),
                                ),
                                child: const Icon(
                                  Icons.send_rounded,
                                  color: AppColors.textPrimary,
                                  size: 20,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  /// Bộ phân tích Markdown đơn giản để làm sạch ## và **...**
  Widget _buildFormattedMessage(String rawText, bool isUser) {
    final baseFontSize = Responsive.font(context, 13.5);
    final baseStyle = TextStyle(
      color: AppColors.textPrimary,
      fontSize: baseFontSize,
      height: 1.55,
    );

    if (isUser) {
      return Text(
        rawText,
        style: baseStyle.copyWith(fontWeight: FontWeight.w500),
      );
    }

    final lines = rawText.split('\n');
    final List<Widget> widgets = [];

    for (final line in lines) {
      final trimmed = line.trim();
      if (trimmed.isEmpty) {
        widgets.add(const SizedBox(height: 8));
        continue;
      }

      // Tiêu đề dạng ## hoặc ###
      if (trimmed.startsWith('### ') || trimmed.startsWith('## ')) {
        final headingText = trimmed.replaceFirst(RegExp(r'^#{2,3}\s+'), '');
        widgets.add(
          Padding(
            padding: const EdgeInsets.only(top: 6, bottom: 4),
            child: Text(
              headingText.replaceAll('**', ''),
              style: TextStyle(
                color: AppColors.primaryDark,
                fontSize: baseFontSize + 1,
                fontWeight: FontWeight.bold,
                height: 1.4,
              ),
            ),
          ),
        );
        continue;
      }

      // Gạch đầu dòng dạng "- " hoặc "* "
      String contentLine = line;
      bool isBullet = false;
      if (trimmed.startsWith('- ') || trimmed.startsWith('* ')) {
        isBullet = true;
        contentLine = trimmed.substring(2);
      }

      // Tách các cụm in đậm **text**
      final spans = <TextSpan>[];
      final regex = RegExp(r'\*\*(.+?)\*\*');
      int lastIndex = 0;

      for (final match in regex.allMatches(contentLine)) {
        if (match.start > lastIndex) {
          spans.add(
            TextSpan(text: contentLine.substring(lastIndex, match.start)),
          );
        }
        spans.add(
          TextSpan(
            text: match.group(1),
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Color(0xFF111827),
            ),
          ),
        );
        lastIndex = match.end;
      }
      if (lastIndex < contentLine.length) {
        spans.add(TextSpan(text: contentLine.substring(lastIndex)));
      }

      final richText = Text.rich(TextSpan(style: baseStyle, children: spans));

      if (isBullet) {
        widgets.add(
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 7, right: 8),
                  child: Icon(
                    Icons.circle,
                    size: 5,
                    color: AppColors.primaryDark,
                  ),
                ),
                Expanded(child: richText),
              ],
            ),
          ),
        );
      } else {
        widgets.add(
          Padding(padding: const EdgeInsets.only(bottom: 4), child: richText),
        );
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: widgets,
    );
  }

  Widget _buildChatBubble(
    ChatViewModel vm,
    ChatMessage msg, {
    required bool isLast,
  }) {
    final isUser = msg.isUser;
    final maxBubbleWidth = MediaQuery.of(context).size.width * 0.80;

    return Padding(
      padding: EdgeInsets.symmetric(vertical: Responsive.s(context, 6)),
      child: Column(
        crossAxisAlignment: isUser
            ? CrossAxisAlignment.end
            : CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: isUser
                ? MainAxisAlignment.end
                : MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!isUser) ...[
                Container(
                  margin: const EdgeInsets.only(right: 8, top: 2),
                  padding: const EdgeInsets.all(7),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.primary.withValues(alpha: 0.2),
                  ),
                  child: const Icon(
                    Icons.psychology_rounded,
                    size: 16,
                    color: AppColors.primaryDark,
                  ),
                ),
              ],
              Flexible(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxBubbleWidth),
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: Responsive.s(context, 15),
                      vertical: Responsive.s(context, 12),
                    ),
                    decoration: BoxDecoration(
                      color: isUser
                          ? AppColors.primary
                          : const Color(0xFFF3F4F6),
                      borderRadius: BorderRadius.only(
                        topLeft: const Radius.circular(18),
                        topRight: const Radius.circular(18),
                        bottomLeft: Radius.circular(isUser ? 18 : 4),
                        bottomRight: Radius.circular(isUser ? 4 : 18),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildFormattedMessage(msg.text, isUser),
                        if (!isUser) ...[
                          const SizedBox(height: 6),
                          Align(
                            alignment: Alignment.centerRight,
                            child: InkWell(
                              onTap: () {
                                Clipboard.setData(
                                  ClipboardData(text: msg.text),
                                );
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Đã sao chép nội dung tư vấn',
                                    ),
                                    duration: Duration(seconds: 1),
                                  ),
                                );
                              },
                              child: const Padding(
                                padding: EdgeInsets.all(2),
                                child: Icon(
                                  Icons.copy_rounded,
                                  size: 14,
                                  color: AppColors.textHint,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (!isUser &&
              isLast &&
              msg.options != null &&
              msg.options!.isNotEmpty)
            Padding(
              padding: EdgeInsets.only(
                left: 38,
                top: Responsive.s(context, 10),
                bottom: Responsive.s(context, 4),
              ),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: msg.options!.map<Widget>((opt) {
                  return InkWell(
                    onTap: () => _onSendMessage(vm, opt),
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: AppColors.primaryDark.withValues(alpha: 0.4),
                        ),
                      ),
                      child: Text(
                        opt,
                        style: TextStyle(
                          fontSize: Responsive.font(context, 12),
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
        ],
      ),
    );
  }
}
