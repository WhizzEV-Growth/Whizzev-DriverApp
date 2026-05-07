import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

class DigiLockerWebView extends StatefulWidget {
  final String url;
  const DigiLockerWebView({Key? key, required this.url}) : super(key: key);

  @override
  State<DigiLockerWebView> createState() => _DigiLockerWebViewState();
}

class _DigiLockerWebViewState extends State<DigiLockerWebView> {
  late final WebViewController _controller;
  bool isLoading = true;
  Timer? _pollTimer;
  bool _isFinished = false;

  @override
  void initState() {
    super.initState();

    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..addJavaScriptChannel(
        'DigiLockerChannel',
        onMessageReceived: (JavaScriptMessage message) {
          _handleJsMessage(message.message);
        },
      )
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (String url) {
            if (mounted) setState(() => isLoading = true);
            print("WebView Page Started: $url");
          },
          onPageFinished: (String url) {
            if (mounted) setState(() => isLoading = false);
            print("WebView Page Finished: $url");

            // --- INJECT SPY SCRIPT ---
            // 1. Mock window.opener for postMessage
            // 2. Poll Storage for success keys
            // 3. Listen for window messages
            _controller.runJavaScript('''
              (function() {
                if (window.digiSpyActive) return;
                window.digiSpyActive = true;

                // Mock Opener
                if (!window.opener) {
                  window.opener = {
                    postMessage: function(msg, origin) {
                      try {
                        var data = typeof msg === 'string' ? msg : JSON.stringify(msg);
                        DigiLockerChannel.postMessage(data);
                      } catch(e) {}
                    }
                  };
                }

                // Poll Storage
                function checkStorage() {
                   try {
                      var keys = ['digilocker_client_id', 'client_id', 'request_id'];
                      for (var i = 0; i < keys.length; i++) {
                         var val = localStorage.getItem(keys[i]) || sessionStorage.getItem(keys[i]);
                         if (val) {
                            DigiLockerChannel.postMessage(JSON.stringify({type: 'found_in_storage', key: keys[i], value: val}));
                         }
                      }
                   } catch(e) {}
                }
                
                setInterval(checkStorage, 800);

                // Listen for messages
                window.addEventListener("message", function(event) {
                  if (event.data) {
                     try {
                       var msg = typeof event.data === 'string' ? event.data : JSON.stringify(event.data);
                       DigiLockerChannel.postMessage(msg);
                     } catch(e) {}
                  }
                });
              })();
            ''');
          },
          onNavigationRequest: (NavigationRequest request) {
            print("Navigating to: ${request.url}");
            // FIX: Removed _checkForClientIdInUrl here.
            // We rely on JS/Storage or manual checks to prevent early closing on redirects.
            return NavigationDecision.navigate;
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.url));

    // --- POLL LOCAL STORAGE (Dart Side) ---
    _pollTimer = Timer.periodic(Duration(seconds: 1), (timer) async {
      await _manualCheckForSuccess();
    });
  }

  Future<void> _manualCheckForSuccess() async {
    if (_isFinished) return;
    try {
      final keys = ["digilocker_client_id", "client_id"];
      for (var key in keys) {
        final result = await _controller.runJavaScriptReturningResult("localStorage.getItem('$key')");
        String id = result.toString().replaceAll('"', '');
        if (id != 'null' && id.isNotEmpty) {
          print("✅ Found ID ($key) via Manual Poll: $id");
          _finish(id);
          return;
        }
      }
    } catch (e) { }
  }

  void _finish(String clientId) {
    if (_isFinished) return;
    _isFinished = true;
    _pollTimer?.cancel();

    print("✅ Closing WebView with Client ID: $clientId");
    if (mounted) {
      Navigator.pop(context, clientId);
    }
  }

  // RECURSIVE SEARCH for client_id in any JSON structure
  String? _findClientId(dynamic data) {
    if (data is Map) {
      // Check common keys
      if (data['client_id'] != null) return data['client_id'].toString();
      if (data['clientId'] != null) return data['clientId'].toString();
      if (data['digilocker_client_id'] != null) return data['digilocker_client_id'].toString();
      if (data['request_id'] != null && data['status'] == 'success') return data['request_id'].toString();

      // Special case for our injected script
      if (data['type'] != null && data['type'].toString().startsWith('found_') && data['value'] != null) {
        return data['value'].toString();
      }

      // Recursive check in nested maps (e.g. data.data.client_id)
      for (var value in data.values) {
        if (value is Map || value is List) {
          String? found = _findClientId(value);
          if (found != null) return found;
        }
      }
    } else if (data is List) {
      for (var item in data) {
        String? found = _findClientId(item);
        if (found != null) return found;
      }
    }
    return null;
  }

  void _handleJsMessage(String message) {
    if (_isFinished) return;

    try {
      print("📩 JS Message: $message");

      dynamic data;
      try {
        data = jsonDecode(message);
      } catch (e) {
        // Not JSON
        return;
      }

      String? clientId = _findClientId(data);

      if (clientId != null && clientId.isNotEmpty && clientId != "null") {
        _finish(clientId);
      }
    } catch (e) {
      print("Error handling JS message: $e");
    }
  }

  bool _checkForClientIdInUrl(String url) {
    if (_isFinished) return true;

    try {
      Uri uri = Uri.parse(url);

      // Filter out internal DigiLocker pages
      if (uri.host.contains("digilocker.gov.in") || uri.host.contains("mercury")) {
        return false;
      }

      String? clientId = uri.queryParameters['client_id'] ??
          uri.queryParameters['clientId'] ??
          uri.queryParameters['clientid'];

      if (clientId != null && clientId.isNotEmpty) {
        print("✅ Captured Client ID from URL: $clientId");
        _finish(clientId);
        return true;
      }
    } catch (e) { }
    return false;
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("DigiLocker Verification", style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.black),
          onPressed: () async {
            await _manualCheckForSuccess();
            if (mounted && !_isFinished) Navigator.pop(context);
          },
        ),
        actions: [
          TextButton(
            onPressed: () async {
              await _manualCheckForSuccess();

              // Only check URL manually if user clicks "Done"
              if (!_isFinished) {
                final currentUrl = await _controller.currentUrl();
                if (currentUrl != null) _checkForClientIdInUrl(currentUrl);
              }

              if (mounted && !_isFinished) Navigator.pop(context);
            },
            child: Text("Done", style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold)),
          )
        ],
      ),
      body: Stack(
        children: [
          WebViewWidget(controller: _controller),
          if (isLoading) const Center(child: CircularProgressIndicator())
        ],
      ),
    );
  }
}