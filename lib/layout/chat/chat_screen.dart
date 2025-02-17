import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../cubits/chat_cubit/chat_cubit.dart';
import '../../models/message_model.dart';
import '../../shared/shared/app_localization.dart';
import '../../shared/shared/components/components.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController textController = TextEditingController();

  @override
  void initState() {
    super.initState();
    BlocProvider.of<ChatCubit>(context).getMyChat();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
        child: Scaffold(
            appBar: AppBar(
              centerTitle: true,
              title: Text(AppLocalizations.of(context).translate("live chat")),
            ),
            body: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(children: [
                  Expanded(child: ChatMessageList()),
                  ChatInputField(textController: textController),
                ]))));
  }
}

class ChatMessageList extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ChatCubit, ChatState>(
      builder: (context, state) {
        if (state is GetMyChatSuccess) {
          final messages = state.myChat.data!.messages ?? [];

          if (messages.isEmpty) {
            return const Center(child: Text("No messages yet."));
          }

          return ListView.builder(
            itemCount: messages.length,
            itemBuilder: (context, index) {
              final message = messages[index];
              final isSender = message.adminId == null;

              return Align(
                alignment: isSender ? Alignment.centerRight : Alignment.centerLeft,
                child: Container(
                  padding: const EdgeInsets.all(10),
                  margin: const EdgeInsets.symmetric(vertical: 5, horizontal: 10),
                  decoration: BoxDecoration(
                    color: isSender ? kMainColor : Colors.grey[300],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    message.message ?? "Empty message",
                    style: TextStyle(color: isSender ? Colors.white : Colors.black),
                  ),
                ),
              );
            },
          );
        } else if (state is GetMyChatFaluire) {
          return Center(child: Text("Error: ${state.errMessage}"));
        } else {
          return const Center(child: CupertinoActivityIndicator());
        }
      },
    );
  }
}

class ChatInputField extends StatelessWidget {
  final TextEditingController textController;
  ChatInputField({required this.textController});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(color: Colors.white, boxShadow: [
        BoxShadow(blurRadius: 2, offset: Offset(0, -2), color: Colors.grey.shade300)
      ]),
      child: Row(
        children: [
          Expanded(
            child: TextField(controller: textController, decoration: InputDecoration(hintText: "Say something...")),
          ),
          IconButton(
            icon: Icon(Icons.send, color: kMainColor),
            onPressed: () async {
              final message = SendMessageModel(message: textController.text);
              await BlocProvider.of<ChatCubit>(context).sendMessageCubit(message);
              await BlocProvider.of<ChatCubit>(context).getMyChat();
              textController.clear();
            },
          ),
        ],
      ),
    );
  }
}