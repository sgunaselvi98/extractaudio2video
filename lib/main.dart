//           // ============================================================================
// // BEST SOLUTION: Native Platform Channels (No external packages needed!)
// // This is the most reliable approach since FFmpegKit is discontinued
// // ============================================================================

// // main.dart
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:file_picker/file_picker.dart';
// import 'package:path_provider/path_provider.dart';
// import 'dart:io';

// // pubspec.yaml dependencies:
// // dependencies:
// //   file_picker: ^8.0.0
// //   path_provider: ^2.1.0
// //   permission_handler: ^11.0.0  # Optional for Android permissions

// void main() {
//   runApp(MyApp());
// }

// class MyApp extends StatelessWidget {
//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       title: 'Audio Extractor',
//       theme: ThemeData(
//         primarySwatch: Colors.deepPurple,
//         useMaterial3: true,
//       ),
//       home: AudioExtractorScreen(),
//     );
//   }
// }

// class AudioExtractorScreen extends StatefulWidget {
//   @override
//   _AudioExtractorScreenState createState() => _AudioExtractorScreenState();
// }

// class _AudioExtractorScreenState extends State<AudioExtractorScreen> {
//   static const platform = MethodChannel('com.yourapp/audio_extractor');

//   String? _videoPath;
//   String? _videoName;
//   String? _audioPath;
//   bool _isProcessing = false;
//   String _statusMessage = 'Select a video to extract audio';

//   Future<void> _pickVideo() async {
//     try {
//       FilePickerResult? result = await FilePicker.platform.pickFiles(
//         type: FileType.video,
//       );

//       if (result != null && result.files.single.path != null) {
//         setState(() {
//           _videoPath = result.files.single.path;
//           _videoName = result.files.single.name;
//           _audioPath = null;
//           _statusMessage = 'Video selected: ${result.files.single.name}';
//         });
//       }
//     } catch (e) {
//       setState(() {
//         _statusMessage = 'Error picking video: $e';
//       });
//     }
//   }

//   Future<void> _extractAudio() async {
//     if (_videoPath == null) {
//       setState(() {
//         _statusMessage = 'Please select a video first';
//       });
//       return;
//     }

//     setState(() {
//       _isProcessing = true;
//       _statusMessage = 'Extracting audio...';
//     });

//     try {
//       final directory = await getExternalStorageDirectory();
//       final timestamp = DateTime.now().millisecondsSinceEpoch;
//       // Use .m4a for better compatibility (works on both Android and iOS)
//       if (directory?.path != null) {
//         final outputPath = '${directory?.path}/audio_$timestamp.m4a';

//         // Call native platform code
//         final String? result = await platform.invokeMethod('extractAudio', {
//           'videoPath': _videoPath,
//           'outputPath': outputPath,
//         });

//         if (result != null) {
//           setState(() {
//             _audioPath = result;
//             _isProcessing = false;
//             _statusMessage = 'Audio extracted successfully!';
//           });
//         } else {
//           setState(() {
//             _isProcessing = false;
//             _statusMessage = 'Failed to extract audio';
//           });
//         }
//       }else{
//          setState(() {
//         _isProcessing = false;
//         _statusMessage = 'Failed to extract audio';
//       });
//       }
//     } on PlatformException catch (e) {
//       setState(() {
//         _isProcessing = false;
//         _statusMessage = 'Error: ${e.message}';
//       });
//     } catch (e) {
//       setState(() {
//         _isProcessing = false;
//         _statusMessage = 'Error: $e';
//       });
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text('Audio Extractor'),
//         elevation: 0,
//       ),
//       body: SingleChildScrollView(
//         padding: EdgeInsets.all(20.0),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.stretch,
//           children: [
//             Container(
//               padding: EdgeInsets.all(24),
//               decoration: BoxDecoration(
//                 color: Colors.deepPurple.withOpacity(0.1),
//                 shape: BoxShape.circle,
//               ),
//               child: Icon(
//                 Icons.audiotrack,
//                 size: 80,
//                 color: Colors.deepPurple,
//               ),
//             ),
//             SizedBox(height: 32),
//             ElevatedButton.icon(
//               onPressed: _isProcessing ? null : _pickVideo,
//               icon: Icon(Icons.video_library),
//               label: Text('Select Video File'),
//               style: ElevatedButton.styleFrom(
//                 padding: EdgeInsets.all(16),
//                 textStyle: TextStyle(fontSize: 16),
//               ),
//             ),
//             if (_videoName != null) ...[
//               SizedBox(height: 8),
//               Text(
//                 'Selected: $_videoName',
//                 textAlign: TextAlign.center,
//                 style: TextStyle(
//                   fontSize: 12,
//                   color: Colors.grey[600],
//                 ),
//               ),
//             ],
//             SizedBox(height: 16),
//             ElevatedButton.icon(
//               onPressed:
//                   (_videoPath != null && !_isProcessing) ? _extractAudio : null,
//               icon: Icon(Icons.music_note),
//               label: Text('Extract Audio'),
//               style: ElevatedButton.styleFrom(
//                 padding: EdgeInsets.all(16),
//                 backgroundColor: Colors.green,
//                 foregroundColor: Colors.white,
//                 textStyle: TextStyle(fontSize: 16),
//               ),
//             ),
//             SizedBox(height: 32),
//             if (_isProcessing) ...[
//               LinearProgressIndicator(),
//               SizedBox(height: 16),
//             ],
//             Card(
//               elevation: 2,
//               child: Padding(
//                 padding: EdgeInsets.all(16.0),
//                 child: Column(
//                   children: [
//                     Icon(
//                       _audioPath != null
//                           ? Icons.check_circle
//                           : Icons.info_outline,
//                       color: _audioPath != null ? Colors.green : Colors.blue,
//                       size: 40,
//                     ),
//                     SizedBox(height: 12),
//                     Text(
//                       _statusMessage,
//                       textAlign: TextAlign.center,
//                       style: TextStyle(
//                         fontSize: 16,
//                         fontWeight: FontWeight.w500,
//                       ),
//                     ),
//                     if (_audioPath != null) ...[
//                       SizedBox(height: 16),
//                       Divider(),
//                       SizedBox(height: 8),
//                       Text(
//                         'Audio saved at:',
//                         style: TextStyle(
//                           fontSize: 12,
//                           color: Colors.grey[600],
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//                       SizedBox(height: 4),
//                       Container(
//                         padding: EdgeInsets.all(8),
//                         decoration: BoxDecoration(
//                           color: Colors.grey[100],
//                           borderRadius: BorderRadius.circular(8),
//                         ),
//                         child: Text(
//                           _audioPath!,
//                           textAlign: TextAlign.center,
//                           style: TextStyle(
//                             fontSize: 11,
//                             color: Colors.green[700],
//                             fontFamily: 'monospace',
//                           ),
//                         ),
//                       ),
//                     ],
//                   ],
//                 ),
//               ),
//             ),
//             SizedBox(height: 24),
//             Card(
//               color: Colors.blue[50],
//               child: Padding(
//                 padding: EdgeInsets.all(12),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Row(
//                       children: [
//                         Icon(Icons.info, size: 16, color: Colors.blue[700]),
//                         SizedBox(width: 8),
//                         Text(
//                           'How it works',
//                           style: TextStyle(
//                             fontWeight: FontWeight.bold,
//                             color: Colors.blue[700],
//                           ),
//                         ),
//                       ],
//                     ),
//                     SizedBox(height: 8),
//                     Text(
//                       '• Uses native platform APIs\n'
//                       '• No external dependencies\n'
//                       '• Extracts to M4A format\n'
//                       '• Fast and reliable',
//                       style: TextStyle(fontSize: 12, color: Colors.blue[900]),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:network_info_plus/network_info_plus.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Audio Transfer',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const AudioTransferPage(),
    );
  }
}

class AudioTransferPage extends StatefulWidget {
  const AudioTransferPage({super.key});

  @override
  State<AudioTransferPage> createState() => _AudioTransferPageState();
}

class _AudioTransferPageState extends State<AudioTransferPage> {
  final int port = 8888;
  ServerSocket? serverSocket;
  bool isReceiving = false;
  String? myIpAddress;
  String receiverIp = '';
  String statusMessage = 'Ready';
  double progress = 0.0;
  final TextEditingController ipController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _getIpAddress();
    _requestPermissions();
  }

  static const platform = MethodChannel('com.yourapp/audio_extractor');

  String? _videoPath;
  String? _videoName;
  String? _audioPath;
  bool _isProcessing = false;
  String _statusMessage = 'Select a video to extract audio';

  Future<void> _pickVideo() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.video,
      );

      if (result != null && result.files.single.path != null) {
        setState(() {
          _videoPath = result.files.single.path;
          _videoName = result.files.single.name;
          _audioPath = null;
          _statusMessage = 'Video selected: ${result.files.single.name}';
        });
      }
    } catch (e) {
      setState(() {
        _statusMessage = 'Error picking video: $e';
      });
    }
  }

  Future<void> _extractAudio() async {
    if (_videoPath == null) {
      setState(() {
        _statusMessage = 'Please select a video first';
      });
      return;
    }

    setState(() {
      _isProcessing = true;
      _statusMessage = 'Extracting audio...';
    });

    try {
      final directory = await getExternalStorageDirectory();
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      // Use .m4a for better compatibility (works on both Android and iOS)
      if (directory?.path != null) {
        final outputPath = '${directory?.path}/audio_$timestamp.m4a';

        // Call native platform code
        final String? result = await platform.invokeMethod('extractAudio', {
          'videoPath': _videoPath,
          'outputPath': outputPath,
        });

        if (result != null) {
          setState(() {
            _audioPath = result;
            _isProcessing = false;
            _statusMessage = 'Audio extracted successfully!';
          });
        } else {
          setState(() {
            _isProcessing = false;
            _statusMessage = 'Failed to extract audio';
          });
        }
      } else {
        setState(() {
          _isProcessing = false;
          _statusMessage = 'Failed to extract audio';
        });
      }
    } on PlatformException catch (e) {
      setState(() {
        _isProcessing = false;
        _statusMessage = 'Error: ${e.message}';
      });
    } catch (e) {
      setState(() {
        _isProcessing = false;
        _statusMessage = 'Error: $e';
      });
    }
  }

  Future<void> _requestPermissions() async {
    await Permission.storage.request();
    if (Platform.isAndroid) {
      await Permission.manageExternalStorage.request();
    }
  }

  Future<void> _getIpAddress() async {
    try {
      final info = NetworkInfo();
      final wifiIP = await info.getWifiIP();
      setState(() {
        myIpAddress = wifiIP ?? 'Unable to get IP';
      });
    } catch (e) {
      setState(() {
        myIpAddress = 'Error: $e';
      });
    }
  }

  Future<void> _startReceiving() async {
    if (isReceiving) {
      await _stopReceiving();
      return;
    }

    try {
      serverSocket = await ServerSocket.bind(InternetAddress.anyIPv4, port);
      setState(() {
        isReceiving = true;
        statusMessage = 'Listening on port $port...';
      });

      serverSocket!.listen((Socket client) async {
        setState(() {
          statusMessage = 'Connected! Receiving file...';
        });

        List<int> bytes = [];
        int totalBytes = 0;
        String? fileName;
        int fileSize = 0;
        bool receivingMetadata = true;

        await for (var data in client) {
          if (receivingMetadata) {
            // First receive metadata (filename and size)
            String metadata = String.fromCharCodes(data);
            List<String> parts = metadata.split('|');
            if (parts.length >= 2) {
              fileName = parts[0];
              fileSize = int.parse(parts[1]);
              receivingMetadata = false;
              client.write('OK');
            }
          } else {
            bytes.addAll(data);
            totalBytes = bytes.length;

            setState(() {
              progress = totalBytes / fileSize;
              statusMessage =
                  'Receiving: ${(progress * 100).toStringAsFixed(1)}%';
            });

            if (totalBytes >= fileSize) {
              break;
            }
          }
        }

        if (fileName != null && bytes.isNotEmpty) {
          await _saveFile(fileName, Uint8List.fromList(bytes));
          setState(() {
            statusMessage = 'File received: $fileName';
            progress = 0.0;
          });
        }

        client.close();
      });
    } catch (e) {
      setState(() {
        statusMessage = 'Error: $e';
        isReceiving = false;
      });
    }
  }

  Future<void> _stopReceiving() async {
    await serverSocket?.close();
    setState(() {
      isReceiving = false;
      serverSocket = null;
      statusMessage = 'Stopped receiving';
    });
  }

  Future<void> _saveFile(String fileName, Uint8List bytes) async {
    try {
      Directory? directory;
      if (Platform.isAndroid) {
        directory = await getExternalStorageDirectory();
        directory = Directory('${directory!.path}/AudioTransfer');
      } else {
        directory = await getApplicationDocumentsDirectory();
      }

      if (!await directory.exists()) {
        await directory.create(recursive: true);
      }

      final file = File('${directory.path}/$fileName');
      await file.writeAsBytes(bytes);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Saved to: ${file.path}')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error saving file: $e')),
        );
      }
    }
  }

  Future<void> _pickAndSendFile() async {
    receiverIp = ipController.text.trim();

    if (receiverIp.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter receiver IP address')),
      );
      return;
    }

    File file = File(_audioPath!);
      String fileName = "Test  ${DateTime.now()}";

      await _sendFile(file, fileName);
  }

  Future<void> _sendFile(File file, String fileName) async {
    Socket? socket;
    try {
      setState(() {
        statusMessage = 'Connecting to $receiverIp:$port...';
        progress = 0.0;
      });

      socket = await Socket.connect(receiverIp, port,
          timeout: const Duration(seconds: 10));

      setState(() {
        statusMessage = 'Connected! Sending file...';
      });

      // Send metadata first
      Uint8List fileBytes = await file.readAsBytes();
      String metadata = '$fileName|${fileBytes.length}';
      socket.write(metadata);

      // Wait for OK response
      await socket.flush();
      await Future.delayed(const Duration(milliseconds: 500));

      // Send file data in chunks
      int chunkSize = 8192;
      int sent = 0;

      for (int i = 0; i < fileBytes.length; i += chunkSize) {
        int end = (i + chunkSize < fileBytes.length)
            ? i + chunkSize
            : fileBytes.length;
        socket.add(fileBytes.sublist(i, end));
        await socket.flush();

        sent = end;
        setState(() {
          progress = sent / fileBytes.length;
          statusMessage = 'Sending: ${(progress * 100).toStringAsFixed(1)}%';
        });

        await Future.delayed(const Duration(milliseconds: 10));
      }

      setState(() {
        statusMessage = 'File sent successfully!';
        progress = 0.0;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('File sent successfully!')),
        );
      }
    } catch (e) {
      setState(() {
        statusMessage = 'Error sending file: $e';
        progress = 0.0;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      await socket?.close();
    }
  }

  @override
  void dispose() {
    _stopReceiving();
    ipController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Audio Transfer'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    const Text(
                      'My IP Address',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      myIpAddress ?? 'Loading...',
                      style: const TextStyle(fontSize: 24, color: Colors.blue),
                    ),
                    const SizedBox(height: 8),
                    Text('Port: $port', style: const TextStyle(fontSize: 16)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Receive Files',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton.icon(
                      onPressed: _startReceiving,
                      icon: Icon(isReceiving ? Icons.stop : Icons.play_arrow),
                      label: Text(
                          isReceiving ? 'Stop Receiving' : 'Start Receiving'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            isReceiving ? Colors.red : Colors.green,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.all(16),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            ElevatedButton.icon(
              onPressed: _isProcessing ? null : _pickVideo,
              icon: Icon(Icons.video_library),
              label: Text('Select Video File'),
              style: ElevatedButton.styleFrom(
                padding: EdgeInsets.all(16),
                textStyle: TextStyle(fontSize: 16),
              ),
            ),
            if (_videoName != null) ...[
              SizedBox(height: 8),
              Text(
                'Selected: $_videoName',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
              ),
            ],
            SizedBox(height: 16),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed:
                  (_videoPath != null && !_isProcessing) ? _extractAudio : null,
              icon: Icon(Icons.music_note),
              label: Text('Extract Audio'),
              style: ElevatedButton.styleFrom(
                padding: EdgeInsets.all(16),
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                textStyle: TextStyle(fontSize: 16),
              ),
            ),
            SizedBox(height: 32),
            if (_isProcessing) ...[
              LinearProgressIndicator(),
              SizedBox(height: 16),
            ],
            Card(
              elevation: 2,
              child: Padding(
                padding: EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    Icon(
                      _audioPath != null
                          ? Icons.check_circle
                          : Icons.info_outline,
                      color: _audioPath != null ? Colors.green : Colors.blue,
                      size: 40,
                    ),
                    SizedBox(height: 12),
                    Text(
                      _statusMessage,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    if (_audioPath != null) ...[
                      SizedBox(height: 16),
                      Divider(),
                      SizedBox(height: 8),
                      Text(
                        'Audio saved at:',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 4),
                      Container(
                        padding: EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.grey[100],
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          _audioPath!,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.green[700],
                            fontFamily: 'monospace',
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            SizedBox(height: 24),
            Card(
              color: Colors.blue[50],
              child: Padding(
                padding: EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.info, size: 16, color: Colors.blue[700]),
                        SizedBox(width: 8),
                        Text(
                          'How it works',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.blue[700],
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 8),
                    Text(
                      '• Uses native platform APIs\n'
                      '• No external dependencies\n'
                      '• Extracts to M4A format\n'
                      '• Fast and reliable',
                      style: TextStyle(fontSize: 12, color: Colors.blue[900]),
                    ),
                  ],
                ),
              ),
            ),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Send Audio File',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: ipController,
                      decoration: const InputDecoration(
                        labelText: 'Receiver IP Address',
                        hintText: 'e.g., 192.168.1.100',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.computer),
                      ),
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton.icon(
                      onPressed: _pickAndSendFile,
                      icon: const Icon(Icons.send),
                      label: const Text('Send Audio'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.all(16),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            Card(
              color: Colors.grey[100],
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Status',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text(statusMessage),
                    if (progress > 0) ...[
                      const SizedBox(height: 8),
                      LinearProgressIndicator(value: progress),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
