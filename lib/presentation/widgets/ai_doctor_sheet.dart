import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import '../../core/theme/app_theme.dart';
import '../../data/services/api_service.dart';

class AiDoctorSheet extends StatefulWidget {
  final String contextData;
  final String initialPrompt;

  const AiDoctorSheet({
    super.key,
    required this.contextData,
    required this.initialPrompt,
  });

  @override
  State<AiDoctorSheet> createState() => _AiDoctorSheetState();
}

class _AiDoctorSheetState extends State<AiDoctorSheet> {
  String _response = "";
  bool _isLoading = true;
  final TextEditingController _chatController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _getInitialAdvice();
  }

  @override
  void dispose() {
    _chatController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _getInitialAdvice() async {
    final advice = await ApiService.getChatResponse(
      "${widget.initialPrompt}\n\nData: ${widget.contextData}",
    );
    if (mounted) {
      setState(() {
        _response = advice;
        _isLoading = false;
      });
    }
  }

  void _askFollowUp() async {
    if (_chatController.text.trim().isEmpty) return;
    final question = _chatController.text.trim();
    setState(() {
      _response += "\n\n**You:** $question\n\n**Dr. DilProtek:** ...thinking...";
      _chatController.clear();
    });

    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });

    final answer = await ApiService.getChatResponse(
      "Context: ${widget.contextData}\n\nPrevious Advice: $_response\n\nUser Question: $question",
    );

    if (mounted) {
      setState(() {
        _response = _response.replaceAll("...thinking...", answer);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.86,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      child: Column(
        children: [
          // Drag handle + Header
          Container(
            padding: const EdgeInsets.fromLTRB(20, 12, 16, 16),
            decoration: const BoxDecoration(
              color: AppTheme.tealSurface,
              borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
              border: Border(bottom: BorderSide(color: AppTheme.borderLight)),
            ),
            child: Column(
              children: [
                Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 14),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryTeal.withValues(alpha: 0.25),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        gradient: AppTheme.heroGradient,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(Icons.medical_services_rounded, color: Colors.white, size: 22),
                    ),
                    const SizedBox(width: 14),
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Dr. DilProtek AI",
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 17,
                            color: AppTheme.darkNavy,
                          ),
                        ),
                        Text(
                          "For guidance only • Consult a real doctor",
                          style: TextStyle(fontSize: 12, color: AppTheme.mutedText),
                        ),
                      ],
                    ),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(Icons.close_rounded, color: AppTheme.slateText),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Chat Area
          Expanded(
            child: _isLoading
                ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(color: AppTheme.primaryTeal),
                        SizedBox(height: 18),
                        Text(
                          "Analyzing medical data...",
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.mutedText,
                          ),
                        ),
                      ],
                    ),
                  )
                : SingleChildScrollView(
                    controller: _scrollController,
                    padding: const EdgeInsets.all(20),
                    child: MarkdownBody(
                      data: _response,
                      styleSheet: MarkdownStyleSheet.fromTheme(Theme.of(context)).copyWith(
                        p: const TextStyle(fontSize: 14, color: AppTheme.darkNavy, height: 1.5),
                      ),
                    ),
                  ),
          ),

          // Input Area
          Container(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: AppTheme.borderLight)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _chatController,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _askFollowUp(),
                    decoration: InputDecoration(
                      hintText: "Ask a follow-up question...",
                      fillColor: AppTheme.softGrey,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide.none,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide.none,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: const BorderSide(color: AppTheme.primaryTeal, width: 1.2),
                      ),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                SizedBox(
                  width: 46,
                  height: 46,
                  child: IconButton(
                    onPressed: _askFollowUp,
                    style: IconButton.styleFrom(
                      backgroundColor: AppTheme.primaryTeal,
                      foregroundColor: Colors.white,
                      shape: const CircleBorder(),
                    ),
                    icon: const Icon(Icons.arrow_upward_rounded, size: 22),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
