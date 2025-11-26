import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flutter/services.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Shop WebView',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const WebViewPage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class WebViewPage extends StatefulWidget {
  const WebViewPage({super.key});

  @override
  State<WebViewPage> createState() => _WebViewPageState();
}

class _WebViewPageState extends State<WebViewPage> {
  bool isLoading = true;
  String? errorMessage;
  int? errorCode;
  String currentUrl = 'https://payment-doc.lailaolab.com/v1';
  InAppWebViewController? webViewController;

  Future<void> _openInBrowser() async {
    const platform = MethodChannel('app.channel.browser');
    try {
      await platform.invokeMethod('openBrowser', {'url': currentUrl});
    } catch (e) {
      debugPrint('Error opening browser: $e');
      // Fallback: Copy URL to clipboard
      await Clipboard.setData(ClipboardData(text: currentUrl));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('คัดลอก URL ไปยังคลิปบอร์ดแล้ว')),
        );
      }
    }
  }

  @override
  void initState() {
    super.initState();
    // ทดสอบว่า WebView ทำงานหรือไม่
    debugPrint('Initializing WebView');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Shop'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              setState(() {
                errorMessage = null;
                isLoading = true;
              });
              webViewController?.reload();
            },
          ),
          IconButton(
            icon: const Icon(Icons.bug_report),
            onPressed: () {
              // แสดง URL ปัจจุบัน
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Debug Info'),
                  content: Text(
                    'URL: $currentUrl\nError: ${errorMessage ?? "ไม่มี"}',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('ปิด'),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      body: Stack(
        children: [
          if (errorMessage != null)
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 48, color: Colors.red),
                  const SizedBox(height: 16),
                  Text(
                    errorCode == -1 || errorCode == -2
                        ? 'ไม่สามารถเชื่อมต่อได้'
                        : 'เกิดข้อผิดพลาด',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Text(
                      errorCode == -1 || errorCode == -2
                          ? 'Android 5.1.1 ไม่รองรับการเข้ารหัสของเว็บไซต์นี้\nกรุณาอัปเดต Android หรือใช้เบราว์เซอร์'
                          : errorMessage!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.grey),
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ElevatedButton.icon(
                        onPressed: _openInBrowser,
                        icon: const Icon(Icons.open_in_browser),
                        label: const Text('เปิดในเบราว์เซอร์'),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: () {
                          setState(() {
                            errorMessage = null;
                            errorCode = null;
                          });
                          webViewController?.reload();
                        },
                        child: const Text('ลองอีกครั้ง'),
                      ),
                    ],
                  ),
                ],
              ),
            )
          else
            InAppWebView(
              initialUrlRequest: URLRequest(
                url: WebUri(
                  'https://payment-doc.lailaolab.com/v1',
                ),
              ),
              initialSettings: InAppWebViewSettings(
                javaScriptEnabled: true,
                domStorageEnabled: true,
                databaseEnabled: true,
                mixedContentMode: MixedContentMode.MIXED_CONTENT_ALWAYS_ALLOW,
                cacheEnabled: true,
                clearCache: false,
                useWideViewPort: true,
                supportZoom: false,
                allowFileAccessFromFileURLs: true,
                allowUniversalAccessFromFileURLs: true,
                minimumFontSize: 1,
                useShouldOverrideUrlLoading: false,
                mediaPlaybackRequiresUserGesture: false,
                allowsInlineMediaPlayback: true,
                transparentBackground: false,
                // เพิ่ม settings สำหรับ compatibility
                builtInZoomControls: false,
                displayZoomControls: false,
                loadWithOverviewMode: true,
                useHybridComposition: true,
              ),
              onWebViewCreated: (controller) {
                webViewController = controller;
                debugPrint('WebView created');
              },
              onLoadStart: (controller, url) {
                debugPrint('Loading URL: $url');
                setState(() {
                  currentUrl = url.toString();
                  isLoading = true;
                  errorMessage = null;
                });
              },
              onLoadStop: (controller, url) {
                debugPrint('Finished loading URL: $url');
                setState(() {
                  currentUrl = url.toString();
                  isLoading = false;
                });
              },
              onLoadError: (controller, url, code, message) {
                debugPrint('WebView error: $code - $message at URL: $url');
                setState(() {
                  isLoading = false;
                  currentUrl = url.toString();
                  errorCode = code;
                  errorMessage = 'Error $code: $message';
                });
              },
              onLoadHttpError: (controller, url, statusCode, description) {
                debugPrint('HTTP error: $statusCode at URL: $url');
                setState(() {
                  isLoading = false;
                  errorMessage = 'HTTP Error $statusCode: $description';
                });
              },
              onConsoleMessage: (controller, consoleMessage) {
                debugPrint('Console: ${consoleMessage.message}');
              },
              onReceivedError: (controller, request, error) {
                debugPrint('Received error: ${error.description}');
              },
              shouldOverrideUrlLoading: (controller, navigationAction) async {
                return NavigationActionPolicy.ALLOW;
              },
            ),
          if (isLoading && errorMessage == null)
            const Center(child: CircularProgressIndicator()),
        ],
      ),
    );
  }
}
