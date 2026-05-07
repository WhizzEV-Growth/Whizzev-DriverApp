import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:whizz_ev/controllers/firestore_methods.dart';
import 'package:path_provider/path_provider.dart';

class TestScreen extends StatefulWidget {
  const TestScreen({super.key});

  @override
  State<TestScreen> createState() => _TestScreenState();
}

class _TestScreenState extends State<TestScreen> {
  late File file;
  final NotificationController _addData = NotificationController();
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    fetchData();
  }
  bool isLoading1 = false;
  Future<String> fetchData() async {
    setState(() {
      isLoading1 = true; // Set isLoading to false to hide the circular progress indicator
    });
    await _addData.fetchProfileData();
    await createFileOfPdfUrl(_addData.profilepic.toString());
    setState(() {
      isLoading1 = false; // Set isLoading to false to hide the circular progress indicator
    });
    return "Data fetched successfully";
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: isLoading1?CircularProgressIndicator():Container(
        child: CircleAvatar(
          radius: 40,
          backgroundImage: FileImage(file),

        ),
      ),
    );
  }
  Future<File> createFileOfPdfUrl(String url) async {
    Completer<File> completer = Completer();
    print("Start download file from internet!");
    try {
      // "https://berlin2017.droidcon.cod.newthinking.net/sites/global.droidcon.cod.newthinking.net/files/media/documents/Flutter%20-%2060FPS%20UI%20of%20the%20future%20%20-%20DroidconDE%2017.pdf";
      // final url = "https://pdfkit.org/docs/guide.pdf";
      final uniqueId = UniqueKey().toString();
      final filename = "$uniqueId.pdf";
      var request = await HttpClient().getUrl(Uri.parse(url));
      var response = await request.close();
      var bytes = await consolidateHttpClientResponseBytes(response);
      var dir = await getApplicationDocumentsDirectory();
      print("Download files");
      print("${dir.path}/$filename");
      file = File("${dir.path}/$filename");
      await file.writeAsBytes(bytes, flush: true);
      completer.complete(file);
    } catch (e) {
      throw Exception('Error parsing asset file!$e');
    }

    return completer.future;
  }
}
