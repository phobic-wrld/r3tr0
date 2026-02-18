import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class SupportPage extends StatefulWidget {
  const SupportPage({super.key});

  @override
  State<SupportPage> createState() => _SupportPageState();
}

class _SupportPageState extends State<SupportPage> {
  final _subjectController = TextEditingController();
  final _messageController = TextEditingController();

  Future<void> submitTicket() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    await FirebaseFirestore.instance
        .collection('support_tickets')
        .add({
      'userId': user.uid,
      'subject': _subjectController.text.trim(),
      'message': _messageController.text.trim(),
      'status': 'open',
      'createdAt': FieldValue.serverTimestamp(),
    });

    // ✅ Fix: Check mounted before using context
    if (!mounted) return;

    Navigator.pop(context);
  }

  @override
  void dispose() {
    _subjectController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Help & Support')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _subjectController,
              decoration: const InputDecoration(labelText: 'Subject'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _messageController,
              maxLines: 5,
              decoration: const InputDecoration(
                labelText: 'Describe your issue',
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: submitTicket,
              child: const Text('Send Message'),
            ),
          ],
        ),
      ),
    );
  }
}
