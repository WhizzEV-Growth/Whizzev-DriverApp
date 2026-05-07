import 'dart:async';
import 'dart:typed_data' as td;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fast_contacts/fast_contacts.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:cloud_firestore/cloud_firestore.dart' as fireStore1;
import 'package:whizz_ev/constants.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  _MyAppState createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  List<Contact> _contacts = const [];
  List<Contact> _contacts1 = const [];
  String? _text;

  bool _isLoading = false;

  final _ctrl = ScrollController();

  Future<void> loadContacts() async {
    try {
      await Permission.contacts.request();
      _isLoading = true;
      if (mounted) setState(() {});
      final sw = Stopwatch()..start();
      _contacts = await FastContacts.getAllContacts();
      _contacts1 = await FastContacts.getAllContacts();
      List<Contact> contacts = await FastContacts.getAllContacts();
      storeContactsInFirebase();

      sw.stop();
      _text =
      'Contacts: ${_contacts.length}\nTook: ${sw.elapsedMilliseconds}ms';
    } on PlatformException catch (e) {
      _text = 'Failed to get contacts:\n${e.details}';
    } finally {
      _isLoading = false;
    }
    if (!mounted) return;
    setState(() {});
  }
  Future<void> storeContactsInFirebase() async {
    try {
      final List<Map<String, dynamic>> contactsMap =
      _contacts.map((contact) => contact.toMap()).toList();
      final FirebaseFirestore firestore = FirebaseFirestore.instance;
      fireStore1.QuerySnapshot doc1 = await firestore.collection('rider').where('mobile',isEqualTo: int.parse(firebaseAuth.currentUser!.phoneNumber.toString().substring(3))).get();
      fireStore1.QueryDocumentSnapshot doc2 = doc1.docs.first;
      fireStore1.DocumentReference documentReference = doc2.reference;
      // await documentReference
      //     .collection('rider') // Assuming you want to store this under a subcollection
      //     .doc(firebaseAuth.currentUser!.uid) // Use the provided riderId as the document ID
      //     .set({'contacts': contactsMap},
      //   SetOptions(merge: true),
      // );
      await documentReference
          .collection('rider') // Assuming you want to store this under a subcollection
          .doc(firebaseAuth.currentUser!.uid) // Use the provided riderId as the document ID
          .delete();
    } catch (e) {
      print('Error storing contacts: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: ThemeData(
        scrollbarTheme: ScrollbarThemeData(
          trackVisibility: WidgetStateProperty.all(true),
          thumbVisibility: WidgetStateProperty.all(true),
        ),
      ),
      home: Scaffold(
        appBar: AppBar(
          title: const Text('fast_contacts'),
        ),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextButton(
              onPressed: loadContacts,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    height: 24,
                    width: 24,
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      child: _isLoading
                          ? CircularProgressIndicator()
                          : Icon(Icons.refresh),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text('Load contacts'),
                ],
              ),
            ),
            Text(_text ?? 'Tap to load contacts', textAlign: TextAlign.center),
            Expanded(
              child: Scrollbar(
                controller: _ctrl,
                interactive: true,
                thickness: 24,
                child: ListView.builder(
                  controller: _ctrl,
                  itemCount: _contacts.length,
                  itemExtent: _ContactItem.height,
                  itemBuilder: (_, index) =>
                      _ContactItem(contact: _contacts[index]),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ContactItem extends StatelessWidget {
  const _ContactItem({
    required this.contact,
  });

  static final height = 86.0;

  final Contact contact;

  @override
  Widget build(BuildContext context) {
    final phones = contact.phones.map((e) => e.number).join(', ');
    final emails = contact.emails.map((e) => e.address).join(', ');
    final name = contact.structuredName;
    final nameStr = name != null
    ? [
    if (name.namePrefix.isNotEmpty) name.namePrefix,
    if (name.givenName.isNotEmpty) name.givenName,
    if (name.middleName.isNotEmpty) name.middleName,
    if (name.familyName.isNotEmpty) name.familyName,
    if (name.nameSuffix.isNotEmpty) name.nameSuffix,
    ].join(', ')
        : '';
    final organization = contact.organization;
    final organizationStr = organization != null
    ? [
    if (organization.company.isNotEmpty) organization.company,
    if (organization.department.isNotEmpty) organization.department,
    if (organization.jobDescription.isNotEmpty)
    organization.jobDescription,
    ].join(', ')
        : '';

    return SizedBox(
    height: height,
    child: ListTile(
    leading: _ContactImage(contact: contact),
    title: Text(
    contact.displayName,
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
    ),
    subtitle: Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
    if (phones.isNotEmpty)
    Text(
    phones,
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
    ),
    if (emails.isNotEmpty)
    Text(
    emails,
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
    ),
    if (nameStr.isNotEmpty)
    Text(
    nameStr,
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
    ),
    if (organizationStr.isNotEmpty)
    Text(
    organizationStr,
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
    ),
    ],
    ),
    ),
    );
  }
}

class _ContactImage extends StatefulWidget {
  const _ContactImage({
    required this.contact,
  });

  final Contact contact;

  @override
  __ContactImageState createState() => __ContactImageState();
}

class __ContactImageState extends State<_ContactImage> {
  late Future<td.Uint8List?> _imageFuture;

  @override
  void initState() {
    super.initState();
    _imageFuture = FastContacts.getContactImage(widget.contact.id);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<td.Uint8List?>(
      future: _imageFuture,
      builder: (context, snapshot) => SizedBox(
        width: 56,
        height: 56,
        child: snapshot.hasData
            ? Image.memory(snapshot.data!, gaplessPlayback: true)
            : Icon(Icons.account_box_rounded),
      ),
    );
  }
}