import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController messageController = TextEditingController();
  final FirebaseFirestore _firebase = FirebaseFirestore.instance;
  final FirebaseAuth auth = FirebaseAuth.instance;
  void message() async {
    final String messageText = messageController.text.trim();
    if (messageText.isEmpty) return;
    final currentUser = auth.currentUser;
    if (currentUser != null) {
      messageController.clear();
      await _firebase.collection('messages').add({
        'text': messageText,
        'senderId': currentUser.uid,
        'senderEmail': currentUser.email,
        'timestamp': FieldValue.serverTimestamp(),
      });
      messageController.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Colors.grey,
        title: Text('chat screen'),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            icon: Icon(Icons.logout),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: _firebase
                  .collection('messages')
                  .orderBy('timestamp', descending: true)
                  .snapshots(),
              builder: (context, asyncSnapshot) {
                if (!asyncSnapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final docs = asyncSnapshot.data!.docs;
                return ListView.builder(
                  reverse: true,
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final data = docs[index].data() as Map<String, dynamic>;
                    final bool isMe = data['senderId'] == auth.currentUser?.uid;
                    return Padding(
                      padding: const EdgeInsets.only(
                        right: 250.0,
                        left: 10,
                        top: 10,
                        bottom: 10,
                      ),
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(20),
                            topRight: Radius.circular(20),
                            bottomRight: Radius.circular(20),
                          ),
                        ),
                        height: 200,

                        child: Column(
                          children: [
                            Text(
                              data['senderEmail'] ?? 'User',
                              style: TextStyle(
                                fontSize: 15,
                                color: isMe ? Colors.white : Colors.black,
                              ),
                            ),
                            SizedBox(height: 10),
                            Text(
                              data['text'] ?? '',
                              style: TextStyle(
                                fontSize: 15,
                                color: isMe ? Colors.white : Colors.black,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          SizedBox(
            height: 70,
            child: Row(
              children: [
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.all(8),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.grey[500],
                        borderRadius: BorderRadius.circular(50),
                      ),
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 8),
                        child: TextField(
                          controller: messageController,
                          decoration: InputDecoration(
                            hintText: 'type a message',
                            hintStyle: TextStyle(color: Colors.grey[800]),
                            border: InputBorder.none,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                CircleAvatar(
                  radius: 22,
                  backgroundColor: Colors.red,
                  child: IconButton(onPressed: message, icon: Icon(Icons.send)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
