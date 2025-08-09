import 'package:talksy/compoenets/user_tile.dart';
import 'package:talksy/pages/chat_page.dart';
import 'package:talksy/services/auth/auth_sevice.dart';
import 'package:talksy/compoenets/my_drawer.dart';
import 'package:talksy/services/chat/chat_service.dart';
import 'package:flutter/material.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final AuthService _authService = AuthService();
  final ChatService _chatService = ChatService();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context); // get theme

    return Scaffold(
      backgroundColor:
          theme.colorScheme.background, // <-- theme-based background
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: theme.colorScheme.primary,
        title: Text('Home Page'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(Icons.edit), // or Icons.create
            tooltip: 'Compose Message',
            onPressed: () => idChecker(context), // <--- calls the method
          ),
        ],
      ),

      body: _buildUserList(),
      drawer: MyDrawer(),
    );
  }

  // Method to build the user list
  Widget _buildUserList() {
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: _chatService.getActiveChats(_authService.getCurrentUser()!.uid),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final chattedUsers = snapshot.data!
            .where((userData) => userData['lastMessageTimestamp'] != null)
            .toList();

        if (chattedUsers.isEmpty) {
          return noChatters();
        }

        return ListView(
          children: chattedUsers
              .map<Widget>((userData) => _buildUserListView(userData, context))
              .toList(),
        );
      },
    );
  }

  Widget _buildUserListView(Map<String, dynamic> user, BuildContext context) {
    if (user['email'] != _authService.getCurrentUser()!.email) {
      return GestureDetector(
        onLongPress: () {
          _showDeleteDialog(context, user);
        },
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 18),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: Colors.blue.shade200, width: 1),
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.blue.withOpacity(0.08),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: UserTile(
            text: user['email'],
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ChatPage(
                    reveiverEmail: user['email'],
                    reveiverId: user['uid'],
                  ),
                ),
              );
            },
          ),
        ),
      );
    } else {
      return Container();
    }
  }

  //------------------------
  // USER-ID CHECKER
  //-----------------------

  void idChecker(BuildContext context) {
    final TextEditingController emailController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          backgroundColor: Colors.grey[900],
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.0),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Enter Email',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: emailController,
                  style: TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: 'user@example.com',
                    hintStyle: TextStyle(color: Colors.grey[400]),
                    filled: true,
                    fillColor: Colors.grey[800],
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text(
                        'Cancel',
                        style: TextStyle(color: Colors.grey[300]),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: () async {
                        String email = emailController.text.trim();

                        // Validate input
                        if (email.isEmpty ||
                            !RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$')
                                .hasMatch(email)) {
                          Navigator.of(context).pop(); // Close dialog
                          showDialog(
                            context: context,
                            builder: (context) => AlertDialog(
                              backgroundColor: Colors.grey[900],
                              title: Text('Invalid Email',
                                  style: TextStyle(color: Colors.white)),
                              content: Text(
                                'Please enter a valid email address.',
                                style: TextStyle(color: Colors.grey[300]),
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.of(context).pop(),
                                  child: Text('OK',
                                      style:
                                          TextStyle(color: Colors.blue[300])),
                                ),
                              ],
                            ),
                          );
                          return;
                        }

                        // Show loading
                        showDialog(
                          context: context,
                          barrierDismissible: false,
                          builder: (context) =>
                              Center(child: CircularProgressIndicator()),
                        );

                        try {
                          final currentUser = _authService.getCurrentUser();
                          final currentEmail = currentUser?.email;

                          if (currentEmail == null) {
                            Navigator.of(context).pop(); // Close loading
                            throw Exception('You are not logged in.');
                          }

                          final userData = await _chatService.getUserByEmail(
                              email, currentEmail);

                          Navigator.of(context).pop(); // Close loading

                          if (userData != null) {
                            Navigator.of(context).pop(); // Close dialog
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => ChatPage(
                                  reveiverEmail: userData['email'],
                                  reveiverId: userData['uid'],
                                ),
                              ),
                            );
                          } else {
                            showDialog(
                              context: context,
                              builder: (context) => AlertDialog(
                                backgroundColor: Colors.grey[900],
                                title: Text(
                                  'User Not Found',
                                  style: TextStyle(color: Colors.white),
                                ),
                                content: Text(
                                  'No user found with email "$email", or it\'s your own email.',
                                  style: TextStyle(color: Colors.grey[300]),
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.of(context).pop(),
                                    child: Text('OK',
                                        style:
                                            TextStyle(color: Colors.blue[300])),
                                  ),
                                ],
                              ),
                            );
                          }
                        } catch (e) {
                          Navigator.of(context).pop(); // Close loading
                          showDialog(
                            context: context,
                            builder: (context) => AlertDialog(
                              backgroundColor: Colors.grey[900],
                              title: Text(
                                'Error',
                                style: TextStyle(color: Colors.white),
                              ),
                              content: Text(
                                'Something went wrong. Please try again.',
                                style: TextStyle(color: Colors.grey[300]),
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.of(context).pop(),
                                  child: Text('OK',
                                      style:
                                          TextStyle(color: Colors.blue[300])),
                                ),
                              ],
                            ),
                          );
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue[800],
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 12,
                        ),
                      ),
                      child: Text(
                        'Check',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget noChatters() {
    return Center(
      child: Container(
        padding: const EdgeInsets.all(24),
        margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
        decoration: BoxDecoration(
          color: Colors.blue.shade50,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.blue.shade100),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Text(
              '😊 No Conversations Yet!',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.blueGrey,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 12),
            Text(
              'Find your friends and start chatting!',
              style: TextStyle(
                fontSize: 16,
                color: Colors.black54,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  void _showDeleteDialog(BuildContext context, Map<String, dynamic> user) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Delete Chat?',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 16),
              Text(
                'Are you sure you want to delete this chat with ${user['email']}?',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    style: TextButton.styleFrom(
                      foregroundColor: Theme.of(context).colorScheme.onSurface,
                    ),
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cancel'),
                  ),
                  const SizedBox(width: 8),
                  FilledButton.tonal(
                    style: FilledButton.styleFrom(
                      backgroundColor:
                          Theme.of(context).colorScheme.errorContainer,
                      foregroundColor:
                          Theme.of(context).colorScheme.onErrorContainer,
                    ),
                    onPressed: () async {
                      final otherUserId = user['uid'];
                      final otherUserEmail = user['email'];

                      // Close the confirmation dialog first
                      Navigator.pop(context);

                      // Step 1: Wait until chat is deleted
                      await _chatService.deleteChat(
                        currentUserId: _authService.getCurrentUser()!.uid,
                        otherUserId: otherUserId,
                      );

                      // Step 3: Rebuild UI (remove user tile, etc.)
                      setState(() {});
                    },
                    child: const Text('Delete'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
