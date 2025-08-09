import 'package:talksy/compoenets/chat_bubble.dart';
import 'package:talksy/services/auth/auth_sevice.dart';
import 'package:talksy/services/chat/chat_service.dart';
import 'package:talksy/themes/theme_provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:talksy/compoenets/emoji_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'dart:typed_data'; // for Flutter web
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:provider/provider.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';

class ChatPage extends StatefulWidget {
  final String reveiverEmail;
  final String reveiverId;

  ChatPage({super.key, required this.reveiverEmail, required this.reveiverId});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  // Text controller
  final TextEditingController _messageController = TextEditingController();

  // Auth and chat service
  final AuthService _authService = AuthService();
  final ChatService _chatService = ChatService();

  //textfield focus node
  final FocusNode myFocusNode = FocusNode();

  // Emoji picker visibility
  bool _isEmojiVisible = false;

  String? _downloadUrl;
  Uint8List? _webImage;

  @override
  void initState() {
    super.initState();

    // Listen for focus changes
    myFocusNode.addListener(() {
      if (myFocusNode.hasFocus) {
        //cause a delay to ensure the focus is set after the widget is built
        Future.delayed(const Duration(milliseconds: 500), () => scrollDown());
      }
    });
  }

  @override
  void dispose() {
    _messageController.dispose();
    myFocusNode.dispose();
    super.dispose();
  }

  // Scroll controller
  final ScrollController _scrollController = ScrollController();
  void scrollDown() {
    _scrollController.animateTo(
      0.0, // because reverse: true flips the list
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }

  // Send a message
  Future<void> _sendMessage() async {
    String message = _messageController.text.trim();

    // Send message if text or image is selected
    if (message.isNotEmpty || _downloadUrl != null) {
      await _chatService.sendMessage(
        receiverId: widget.reveiverId,
        message: message,
        imageUrl: _downloadUrl,
      );

      _messageController.clear();
      _downloadUrl = null; // clear after sending

      // Scroll to bottom after sending
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scrollController.hasClients) {
          _scrollController.animateTo(
            0.0,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
          );
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.colorScheme.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.grey,
        centerTitle: true,
        title: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.grey[300], // Match received bubble shade
            borderRadius: BorderRadius.circular(30),
          ),
          child: Text(
            widget.reveiverEmail.contains('@')
                ? widget.reveiverEmail.split('@').first
                : widget.reveiverEmail,
            style: const TextStyle(
              color: Colors.black87,
              fontWeight: FontWeight.w500,
              fontSize: 16,
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          // Message list
          Expanded(child: _buildMessageList()),

          // Message input field
          _buildMessageInput(context),
        ],
      ),
    );
  }

  // Build the message list
  // This method fetches messages from Firestore and displays them

  Widget _buildMessageList() {
    String? currentUserId = _authService.getCurrentUser()?.uid;
    if (currentUserId == null)
      return const Center(child: Text('Not authenticated'));

    return Container(
      padding: const EdgeInsets.all(6),
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.transparent, // Match sent bubble shade
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: const Color.fromARGB(
              255, 73, 71, 71)!, // Match received bubble shade
          width: 2,
        ),
      ),
      child: StreamBuilder(
        stream: _chatService.getMessages(currentUserId, widget.reveiverId),
        builder: (context, snapshot) {
          // Error
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          // Loading
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          // Message list
          return ListView(
            controller: _scrollController,
            reverse: true, // Show latest messages at the bottom
            padding: const EdgeInsets.only(top: 10, bottom: 10),
            children: snapshot.data!.docs
                .map((doc) => _buildMessageItem(doc))
                .toList()
                .reversed
                .toList(), // Reverse the list to match 'reverse: true'
          );
        },
      ),
    );
  }

  Widget _buildMessageItem(DocumentSnapshot doc) {
    Map<String, dynamic> message = doc.data() as Map<String, dynamic>;
    bool isSentByMe = message['senderId'] == _authService.getCurrentUser()!.uid;

    // Check if imageUrl exists
    String? imageUrl = message['imageUrl'] as String?;

    return GestureDetector(
      onLongPress: isSentByMe
          ? () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Delete Message'),
                  content: const Text('Do you want to delete this message?'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),

                      child: const Text('Cancel'),
                    ),
                    TextButton(
                      onPressed: () async {
                        await doc.reference.delete();
                        Navigator.of(context).pop();
                      },
                  style: TextButton.styleFrom(
                    backgroundColor: Colors.red, // Blue background
                    foregroundColor: Colors.white, // White text
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  ),
                  child: const Text(
                    'Delete',
                  ),
                    ),
                  ],
                ),
              );
            }
          : null,
      child: Container(
        alignment: isSentByMe ? Alignment.centerRight : Alignment.centerLeft,
        padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
        child: ChatBubble(
          message: message['text'] ?? '',
          imageUrl: imageUrl, // NEW: pass image

          isCurrentUser: isSentByMe,
        ),
      ),
    );
  }

  Widget _buildMessageInput(BuildContext context) {
    bool isDarkMode = Provider.of<ThemeProvider>(context).isDarkMode;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            // Emoji toggle button
            IconButton(
              icon: Icon(Icons.emoji_emotions_outlined,
                  color: isDarkMode ? Colors.white : Colors.black),
              onPressed: () {
                setState(() {
                  _isEmojiVisible = !_isEmojiVisible;

                  // Unfocus textfield when emoji picker is shown
                  if (_isEmojiVisible) {
                    FocusScope.of(context).unfocus();
                  } else {
                    FocusScope.of(context).requestFocus(myFocusNode);
                  }
                });
              },
            ),

            // Text field
            Expanded(
              child: Container(
                margin: const EdgeInsets.only(left: 5, right: 5),
                child: TextField(
                  focusNode: myFocusNode,
                  controller: _messageController,
                  style: TextStyle(
                    color: isDarkMode ? Colors.white : Colors.black,
                  ),
                  onTap: () {
                    setState(() {});
                  },
                  decoration: InputDecoration(
                    hintText: "Type a message",
                    filled: true,
                    fillColor: isDarkMode ? Colors.grey[900] : Colors.grey[200],
                    hintStyle: TextStyle(
                      color: isDarkMode
                          ? Colors.white
                          : const Color.fromARGB(255, 101, 101, 101),
                      fontStyle: FontStyle.italic,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide.none,
                    ),
                    suffixIcon: IconButton(
                      icon: Icon(
                        Icons.attach_file,
                        color: isDarkMode ? Colors.white : Colors.black,
                      ),
                      onPressed: _pickAndPreviewImage,
                    ),
                  ),
                ),
              ),
            ),

            // Send button
            Container(
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.green,
              ),
              margin: const EdgeInsets.only(right: 12),
              child: IconButton(
                icon: const Icon(Icons.send, color: Colors.white),
                onPressed: _sendMessage,
              ),
            ),
          ],
        ),
        // Emoji Picker
        CustomEmojiPicker(
          isVisible: _isEmojiVisible,
          onEmojiSelected: (emoji) {
            _messageController.text += emoji;
          },
        ),
      ],
    );
  }

//=================
//preview  image
//=================

  Future<void> _pickAndPreviewImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);

    if (image != null) {
      // For web, read as bytes
      if (kIsWeb) {
        final bytes = await image.readAsBytes();
        setState(() {
          _webImage = bytes;
        });
      }

      // Show preview dialog
      if (!mounted) return;
      bool shouldSend = await showDialog(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text('Image Preview'),
              content: kIsWeb && _webImage != null
                  ? Image.memory(_webImage!)
                  : Image.file(File(image.path)),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.grey[600],
                  ),
                  child: const Text('Cancel'),
                ),
                const SizedBox(width: 8), // Add some spacing between buttons
                TextButton(
                  onPressed: () => Navigator.pop(context, true),
                  style: TextButton.styleFrom(
                    backgroundColor: Colors.blue, // Blue background
                    foregroundColor: Colors.white, // White text
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  ),
                  child: const Text('Send'),
                )
              ],
            ),
          ) ??
          false;

      if (shouldSend) {
        await _uploadAndSendImage(image);
      } else {
        setState(() {
          _webImage = null;
        });
      }
    }
  }

  //=================
  // Upload and send image
  //=================

  Future<void> _uploadAndSendImage(XFile image) async {
    try {
      // Show loading spinner
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()),
      );

      String cloudName = "dgd9kzu7o";
      String uploadPreset = "mypreset";
      String imageUrl = "";

      if (kIsWeb) {
        // ✅ WEB: read as bytes and send as base64
        Uint8List bytes = await image.readAsBytes();
        String base64Image = base64Encode(bytes);

        final response = await http.post(
          Uri.parse("https://api.cloudinary.com/v1_1/$cloudName/image/upload"),
          body: {
            "file": "data:image/jpeg;base64,$base64Image",
            "upload_preset": uploadPreset,
          },
        );

        if (response.statusCode == 200) {
          imageUrl = jsonDecode(response.body)["secure_url"];
          print("✅ Image uploaded successfully: $imageUrl");

          _downloadUrl = imageUrl; // store for _sendMessage
          await _sendMessage(); // send message with image
        } else {
          throw Exception("Cloudinary upload failed: ${response.body}");
        }
      } else {
        // ✅ MOBILE: send as multipart file
        var request = http.MultipartRequest(
          "POST",
          Uri.parse("https://api.cloudinary.com/v1_1/$cloudName/image/upload"),
        );
        request.fields["upload_preset"] = uploadPreset;
        request.files
            .add(await http.MultipartFile.fromPath("file", image.path));

        var res = await request.send();
        var resBody = await res.stream.bytesToString();

        if (res.statusCode == 200) {
          imageUrl = jsonDecode(resBody)["secure_url"];
          print("✅ Image uploaded successfully: $imageUrl");
          _downloadUrl = imageUrl; // store for _sendMessage
          await _sendMessage();
        } else {
          throw Exception("Cloudinary upload failed: $resBody");
        }
      }

      Navigator.of(context).pop(); // close loading

      // ✅ Now send the image URL in your chat message
    } catch (e) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to upload image: $e")),
      );
    }
  }
}
