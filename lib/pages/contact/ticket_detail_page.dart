import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:siopay/common.dart';
import 'package:siopay/models/support_ticket.dart';
import 'package:siopay/network/network_result.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:io';

import 'package:siopay/widgets/m_app_bar.dart';
import 'package:siopay/l10n/app_localizations.dart';
import 'package:url_launcher/url_launcher.dart';

// Local message structure for UI display
class LocalMessage {
  final String message;
  final String senderName;
  final String timestamp;
  final bool isCurrentUser;
  final String? imagePath; // Keep for backward compatibility
  final List<Attachments>? attachments; // Support multiple attachments

  LocalMessage({
    required this.message,
    required this.senderName,
    required this.timestamp,
    required this.isCurrentUser,
    this.imagePath,
    this.attachments,
  });
}

class TicketDetailPage extends StatefulWidget {
  final SupportTicketResponseData ticket;

  const TicketDetailPage({Key? key, required this.ticket}) : super(key: key);

  @override
  State<TicketDetailPage> createState() => _TicketDetailPageState();
}

class _TicketDetailPageState extends State<TicketDetailPage> {
  final TextEditingController _responseController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FocusNode _textFieldFocusNode = FocusNode();
  bool _sending = false;
  bool _loading = false;
  SupportTicketResponseData? _ticket;

  // Attachment related variables
  File? _selectedFile;
  String? _selectedFileName;

  final List<LocalMessage> _localMessages = [];

  @override
  void initState() {
    super.initState();
    _ticket = widget.ticket;

    // Add focus listener to automatically scroll when text field is focused
    _textFieldFocusNode.addListener(() {
      if (_textFieldFocusNode.hasFocus) {
        Future.delayed(const Duration(milliseconds: 600), () {
          if (mounted && _scrollController.hasClients) {
            _scrollController.animateTo(
              _scrollController.position.maxScrollExtent,
              duration: const Duration(milliseconds: 400),
              curve: Curves.easeInOut,
            );
          }
        });
      }
    });

    // Messages list starts empty - description is shown separately above
    _loadTicketDetails();
  }

  Future<void> _loadTicketDetails() async {
    if (mounted) {
      setState(() {
        _loading = true;
      });
    }

    try {
      final result =
          await transferService.getSupportTicketDetails(widget.ticket.id ?? 0);

      if (result is SuccessState) {
        final responseData = result.value;
        print('API Response: $responseData'); // Debug log

        if (responseData != null) {
          // Extract the ticket data from the response
          final ticketData = responseData['data'];
          print('Ticket Data: $ticketData'); // Debug log

          if (ticketData != null) {
            if (mounted) {
              setState(() {
                _ticket = SupportTicketResponseData.fromJson(ticketData);

                // Load existing responses into local messages list
                _localMessages.clear();
                if (_ticket?.responses != null &&
                    _ticket!.responses!.isNotEmpty) {
                  print(
                      'Loading ${_ticket!.responses!.length} responses'); // Debug log
                  for (var response in _ticket!.responses!) {
                    _localMessages.add(LocalMessage(
                      message: response.message ?? '',
                      senderName: response.user?.name ?? '',
                      timestamp: response.createdAt ?? '',
                      isCurrentUser: response.user?.type == 'mobile',
                      imagePath: response.attachments?.isNotEmpty ?? false
                          ? response.attachments![0].publicUrl
                          : null, // Keep for backward compatibility
                      attachments:
                          response.attachments, // Include all attachments
                    ));
                  }
                } else {
                  print('No responses found or responses is null'); // Debug log
                }

                // Add the original ticket description as the first message if no responses exist
                if (_localMessages.isEmpty &&
                    _ticket?.description != null &&
                    _ticket!.description!.isNotEmpty) {
                  _localMessages.add(LocalMessage(
                    message: _ticket!.description!,
                    senderName: 'User',
                    timestamp: _ticket?.createdAt ?? '',
                    isCurrentUser: false,
                    imagePath: null,
                  ));
                  print(
                      'Added original description as first message'); // Debug log
                }

                _loading = false;
              });
            }
          } else {
            if (mounted) {
              setState(() {
                _loading = false;
              });
            }
          }
        } else {
          if (mounted) {
            setState(() {
              _loading = false;
            });
          }
        }
      } else {
        if (mounted) {
          setState(() {
            _loading = false;
          });
        }
      }
    } catch (e) {
      print('Error loading ticket details: $e'); // Debug log
      if (mounted) {
        setState(() {
          _loading = false;
        });
        // Get localization from context when available
        final l10n = AppLocalizations.of(context);
        if (l10n != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('${l10n.failedToLoadTicketDetails} $e'),
              backgroundColor: Colors.red,
              behavior: SnackBarBehavior.floating,
              margin: EdgeInsets.all(16.w),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.r),
              ),
            ),
          );
        }
      }
    }
  }

  Future<void> _sendResponse() async {
    // Text message is required, file attachment is optional
    if (!_canSend()) {
      // Show message that text is required
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Please enter a message'),
            backgroundColor: Colors.orange,
            behavior: SnackBarBehavior.floating,
            margin: EdgeInsets.all(16.w),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12.r),
            ),
          ),
        );
      }
      return;
    }

    setState(() {
      _sending = true;
    });

    try {
      // Send message with optional file attachment
      final result = await transferService.addTicketMessage(
        ticketId: widget.ticket.id ?? 0,
        message: _responseController.text.trim(),
        filePaths: _selectedFile != null ? [_selectedFile!.path] : null,
      );

      if (result is SuccessState) {
        // Message sent successfully
        // Add message to local list
        final l10n = AppLocalizations.of(context);
        if (l10n != null) {
          setState(() {
            _localMessages.add(LocalMessage(
              message: _responseController.text.trim(),
              senderName: l10n.me,
              timestamp: DateTime.now().toIso8601String(),
              isCurrentUser: true,
              imagePath: _selectedFile?.path,
            ));
          });
        }

        // Clear the form
        _responseController.clear();
        _removeFile();

        // Refresh ticket details to get any server-side updates
        await _loadTicketDetails();
      } else {
        final l10n = AppLocalizations.of(context);
        if (l10n != null) {
          throw Exception(l10n.failedToSendMessage);
        } else {
          throw Exception('Failed to send message');
        }
      }

      if (mounted) {
        final l10n = AppLocalizations.of(context);
        if (l10n != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(l10n.responseSentSuccessfully),
              backgroundColor: Colors.green,
              behavior: SnackBarBehavior.floating,
              margin: EdgeInsets.all(16.w),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.r),
              ),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        final l10n = AppLocalizations.of(context);
        if (l10n != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('${l10n.failedToSendResponse} $e'),
              backgroundColor: Colors.red,
              behavior: SnackBarBehavior.floating,
              margin: EdgeInsets.all(16.w),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.r),
              ),
            ),
          );
        }
      }
    } finally {
      if (mounted) {
        setState(() {
          _sending = false;
        });
      }
    }
  }

  // Pick file for attachment
  Future<void> _pickFile() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['jpg', 'jpeg', 'png', 'gif', 'pdf', 'doc', 'docx'],
        allowMultiple: false,
      );

      if (result != null && result.files.isNotEmpty) {
        final file = File(result.files.first.path!);
        final fileName = result.files.first.name;

        setState(() {
          _selectedFile = file;
          _selectedFileName = fileName;
        });

        // Show success message
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('File selected: $fileName'),
              backgroundColor: Colors.green,
              behavior: SnackBarBehavior.floating,
              margin: EdgeInsets.all(16.w),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.r),
              ),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error picking file: $e'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
            margin: EdgeInsets.all(16.w),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12.r),
            ),
          ),
        );
      }
    }
  }

  // Remove selected file
  void _removeFile() {
    setState(() {
      _selectedFile = null;
      _selectedFileName = null;
    });
  }

  // Check if send button should be enabled
  bool _canSend() {
    // Require text message, file attachment is optional
    return _responseController.text.trim().isNotEmpty;
  }

  // Check if ticket is resolved
  bool _isTicketResolved() {
    return _ticket?.status?.toLowerCase() == 'resolved';
  }

  // Check if the image path is a network URL
  bool _isNetworkImage(String imagePath) {
    return imagePath.startsWith('http://') || imagePath.startsWith('https://');
  }

  // Check if file is an image
  bool _isImageFile(String fileName) {
    final imageExtensions = ['jpg', 'jpeg', 'png', 'gif', 'bmp', 'webp'];
    final extension = fileName.toLowerCase().split('.').last;
    return imageExtensions.contains(extension);
  }

  // Get appropriate icon for file type
  IconData _getFileIcon(String fileName) {
    final extension = fileName.toLowerCase().split('.').last;
    switch (extension) {
      case 'pdf':
        return Icons.picture_as_pdf;
      case 'doc':
      case 'docx':
        return Icons.description;
      case 'xls':
      case 'xlsx':
        return Icons.table_chart;
      case 'ppt':
      case 'pptx':
        return Icons.slideshow;
      case 'txt':
        return Icons.text_snippet;
      case 'zip':
      case 'rar':
      case '7z':
        return Icons.archive;
      case 'mp3':
      case 'wav':
      case 'aac':
        return Icons.audio_file;
      case 'mp4':
      case 'avi':
      case 'mov':
        return Icons.video_file;
      case 'jpg':
      case 'jpeg':
      case 'png':
      case 'gif':
      case 'bmp':
      case 'webp':
        return Icons.image;
      default:
        return Icons.insert_drive_file;
    }
  }

  // Get color for file type
  Color _getFileIconColor(String fileName) {
    final extension = fileName.toLowerCase().split('.').last;
    switch (extension) {
      case 'pdf':
        return Colors.red.shade600;
      case 'doc':
      case 'docx':
        return Colors.blue.shade600;
      case 'xls':
      case 'xlsx':
        return Colors.green.shade600;
      case 'ppt':
      case 'pptx':
        return Colors.orange.shade600;
      case 'txt':
        return Colors.grey.shade600;
      case 'zip':
      case 'rar':
      case '7z':
        return Colors.purple.shade600;
      case 'mp3':
      case 'wav':
      case 'aac':
        return Colors.pink.shade600;
      case 'mp4':
      case 'avi':
      case 'mov':
        return Colors.indigo.shade600;
      case 'jpg':
      case 'jpeg':
      case 'png':
      case 'gif':
      case 'bmp':
      case 'webp':
        return Colors.teal.shade600;
      default:
        return Colors.grey.shade600;
    }
  }

  // Get file size in readable format
  String _getFileSize(File file) {
    try {
      final bytes = file.lengthSync();
      if (bytes < 1024) {
        return '${bytes} B';
      } else if (bytes < 1024 * 1024) {
        return '${(bytes / 1024).toStringAsFixed(1)} KB';
      } else if (bytes < 1024 * 1024 * 1024) {
        return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
      } else {
        return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
      }
    } catch (e) {
      return 'Unknown size';
    }
  }

  // Check if URL is a PDF
  bool _isPdfUrl(String url) {
    return url.toLowerCase().contains('.pdf') ||
        url.toLowerCase().contains('pdf');
  }

  // Open image in full screen viewer
  void _openImageViewer(String imagePath) {
    // Build full URL for images too
    final fullImageUrl = _buildFullUrl(imagePath);
    print('Opening image: $imagePath -> $fullImageUrl');

    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            ImageViewerPage(imagePath: fullImageUrl),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
        transitionDuration: const Duration(milliseconds: 300),
        barrierDismissible: true,
        opaque: false,
      ),
    );
  }

  // Build full URL from relative path
  String _buildFullUrl(String? path) {
    const String baseUrl = 'https://siopay.eu';

    if (path == null || path.isEmpty) {
      return '';
    }

    // If already a full URL, return as is
    if (path.startsWith('http://') || path.startsWith('https://')) {
      return path;
    }

    // If starts with /, remove it to avoid double slashes
    String cleanPath = path.startsWith('/') ? path.substring(1) : path;

    // Construct full URL
    return '$baseUrl/$cleanPath';
  }

  // Open any file (PDF, documents, etc.) in system's default app
  Future<void> _openFile(String filePath, String fileName) async {
    try {
      // Build full URL if it's a relative path
      final fullUrl = _buildFullUrl(filePath);

      print('Original file path: $filePath');
      print('Full URL: $fullUrl');
      print('File name: $fileName');

      if (fullUrl.isEmpty) {
        _showErrorMessage('File URL is not available');
        return;
      }

      if (fullUrl.startsWith('http://') || fullUrl.startsWith('https://')) {
        // For URLs, launch directly
        final uri = Uri.parse(fullUrl);
        print('Parsed URI: $uri');

        if (await canLaunchUrl(uri)) {
          print('URL can be launched, opening...');
          await launchUrl(uri, mode: LaunchMode.externalApplication);
        } else {
          print(
              'Cannot launch URL with external app, trying in-app browser...');
          // Try with in-app browser mode as fallback
          try {
            await launchUrl(uri, mode: LaunchMode.inAppBrowserView);
          } catch (e) {
            print('In-app browser also failed: $e');
            _showErrorMessage(
                'Could not open file: $fileName\nTried URL: $fullUrl');
          }
        }
      } else {
        // For local files, create file URI
        final file = File(fullUrl);
        if (await file.exists()) {
          final uri = Uri.file(file.path);
          print('Local file URI: $uri');

          if (await canLaunchUrl(uri)) {
            await launchUrl(uri, mode: LaunchMode.externalApplication);
          } else {
            _showErrorMessage('Could not open file: $fileName');
          }
        } else {
          print('Local file does not exist: $fullUrl');
          _showErrorMessage('File not found: $fileName');
        }
      }
    } catch (e) {
      print('Error opening file: $e');
      _showErrorMessage('Failed to open file: $fileName\nError: $e');
    }
  }

  // Open PDF in system's default PDF viewer (legacy method for backward compatibility)
  Future<void> _openPdfViewer(String pdfPath) async {
    await _openFile(pdfPath, 'PDF Document');
  }

  void _showErrorMessage(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
          margin: EdgeInsets.all(16.w),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.r),
          ),
        ),
      );
    }
  }

  // Show file info dialog with options
  void _showFileInfoDialog(Attachments attachment) {
    final fileName = attachment.originalName ?? 'Unknown file';
    final fileSize = attachment.fileSizeHuman ?? 'Unknown size';
    final originalUrl = attachment.publicUrl ?? '';
    final fullUrl = _buildFullUrl(originalUrl);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'File Details',
          style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.w600),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // File icon and name
            Row(
              children: [
                Container(
                  width: 40.w,
                  height: 40.w,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8.r),
                    color: _getFileIconColor(fileName).withOpacity(0.1),
                  ),
                  child: Icon(
                    _getFileIcon(fileName),
                    color: _getFileIconColor(fileName),
                    size: 24.r,
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        fileName,
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        fileSize,
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 16.h),

            // Original URL
            Text(
              'Original URL:',
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.w600,
                color: Colors.grey[700],
              ),
            ),
            SizedBox(height: 4.h),
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(8.w),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(6.r),
              ),
              child: Text(
                originalUrl.isNotEmpty ? originalUrl : 'No URL available',
                style: TextStyle(
                  fontSize: 10.sp,
                  color: Colors.grey[700],
                  fontFamily: 'monospace',
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            SizedBox(height: 12.h),

            // Full URL
            Text(
              'Full URL (with base):',
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.w600,
                color: Colors.grey[700],
              ),
            ),
            SizedBox(height: 4.h),
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(8.w),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(6.r),
                border: Border.all(color: Colors.blue[200]!),
              ),
              child: Text(
                fullUrl.isNotEmpty ? fullUrl : 'No URL available',
                style: TextStyle(
                  fontSize: 10.sp,
                  color: Colors.blue[800],
                  fontFamily: 'monospace',
                  fontWeight: FontWeight.w500,
                ),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('Cancel'),
          ),
          if (fullUrl.isNotEmpty) ...[
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                if (_isImageFile(fileName)) {
                  _openImageViewer(originalUrl);
                } else {
                  _openFile(originalUrl, fileName);
                }
              },
              child: Text('Open File'),
            ),
          ],
        ],
      ),
    );
  }

  // Build simple PDF placeholder
  Widget _buildPdfPlaceholder() {
    return Container(
      color: Colors.red[50],
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.picture_as_pdf,
            color: Colors.red[600],
            size: 40.r,
          ),
          SizedBox(height: 8.h),
          Text(
            'PDF',
            style: TextStyle(
              color: Colors.red[600],
              fontSize: 12.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            'Tap to open',
            style: TextStyle(
              color: Colors.red[400],
              fontSize: 10.sp,
            ),
          ),
        ],
      ),
    );
  }

  // Build attachments grid for multiple files
  Widget _buildAttachmentsGrid(List<Attachments> attachments) {
    if (attachments.isEmpty) return const SizedBox.shrink();

    return Container(
      margin: EdgeInsets.only(top: 8.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Attachments (${attachments.length})',
                style: TextStyle(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey[700],
                ),
              ),
              GestureDetector(
                onTap: () {
                  // Debug: Print all attachment URLs
                  print('=== ATTACHMENT DEBUG INFO ===');
                  for (int i = 0; i < attachments.length; i++) {
                    final att = attachments[i];
                    print('Attachment ${i + 1}:');
                    print('  Name: ${att.originalName}');
                    print('  Original URL: ${att.publicUrl}');
                    print('  Full URL: ${_buildFullUrl(att.publicUrl)}');
                    print('  Size: ${att.fileSizeHuman}');
                    print('  ID: ${att.id}');
                    print('  Uploaded: ${att.uploadedAt}');
                    print('---');
                  }
                  print('=== END DEBUG INFO ===');

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Attachment URLs printed to console'),
                      duration: Duration(seconds: 2),
                    ),
                  );
                },
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                  decoration: BoxDecoration(
                    color: Colors.blue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                  // child: Text(
                  //   'DEBUG',
                  //   style: TextStyle(
                  //     fontSize: 8.sp,
                  //     color: Colors.blue[700],
                  //     fontWeight: FontWeight.w600,
                  //   ),
                  // ),
                ),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: attachments.length > 1 ? 2 : 1,
              crossAxisSpacing: 8.w,
              mainAxisSpacing: 8.h,
              childAspectRatio: 2.5,
            ),
            itemCount: attachments.length,
            itemBuilder: (context, index) {
              final attachment = attachments[index];
              final fileName = attachment.originalName ?? 'Unknown file';
              final isImage = _isImageFile(fileName);

              return GestureDetector(
                onTap: () {
                  if (attachment.publicUrl != null &&
                      attachment.publicUrl!.isNotEmpty) {
                    print('Tapping attachment: ${attachment.originalName}');
                    print('URL: ${attachment.publicUrl}');

                    // Show loading toast
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                            'Opening ${attachment.originalName ?? 'file'}...'),
                        duration: Duration(seconds: 2),
                        backgroundColor: Colors.blue,
                        behavior: SnackBarBehavior.floating,
                        margin: EdgeInsets.all(16.w),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                      ),
                    );

                    if (isImage) {
                      _openImageViewer(attachment.publicUrl!);
                    } else {
                      // Use the improved file opening method for all non-image files
                      _openFile(attachment.publicUrl!, fileName);
                    }
                  } else {
                    _showErrorMessage('File URL is not available');
                    print('Attachment URL is null or empty for: $fileName');
                  }
                },
                onLongPress: () {
                  // Show file details dialog on long press
                  _showFileInfoDialog(attachment);
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.grey[50],
                    borderRadius: BorderRadius.circular(8.r),
                    border: Border.all(color: Colors.grey[300]!),
                  ),
                  padding: EdgeInsets.all(8.w),
                  child: Row(
                    children: [
                      // File icon or image thumbnail
                      Container(
                        width: 32.w,
                        height: 32.w,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(6.r),
                          color: _getFileIconColor(fileName).withOpacity(0.1),
                        ),
                        child: isImage && attachment.publicUrl != null
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(6.r),
                                child: Image.network(
                                  _buildFullUrl(attachment.publicUrl!),
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) {
                                    print(
                                        'Failed to load thumbnail: ${_buildFullUrl(attachment.publicUrl!)}');
                                    return Icon(
                                      _getFileIcon(fileName),
                                      color: _getFileIconColor(fileName),
                                      size: 18.r,
                                    );
                                  },
                                ),
                              )
                            : Icon(
                                _getFileIcon(fileName),
                                color: _getFileIconColor(fileName),
                                size: 18.r,
                              ),
                      ),
                      SizedBox(width: 8.w),
                      // File info
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              fileName,
                              style: TextStyle(
                                fontSize: 11.sp,
                                fontWeight: FontWeight.w600,
                                color: Colors.black87,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            if (attachment.fileSizeHuman != null) ...[
                              SizedBox(height: 2.h),
                              Text(
                                attachment.fileSizeHuman!,
                                style: TextStyle(
                                  fontSize: 10.sp,
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      // Download/view indicator with menu hint
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            isImage ? Icons.visibility : Icons.download,
                            color: Colors.grey[500],
                            size: 16.r,
                          ),
                          SizedBox(height: 2.h),
                          Container(
                            width: 3.w,
                            height: 3.w,
                            decoration: BoxDecoration(
                              color: Colors.grey[400],
                              shape: BoxShape.circle,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  // Continue with the rest of the widget build methods...
  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'open':
        return Colors.blue;
      case 'in_progress':
        return Colors.orange;
      case 'resolved':
        return Colors.green;
      case 'closed':
        return Colors.grey;
      default:
        return Colors.grey;
    }
  }

  Color _getPriorityColor(String priority) {
    switch (priority.toLowerCase()) {
      case 'low':
        return Colors.green;
      case 'medium':
        return Colors.orange;
      case 'high':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String _formatDate(String? dateString) {
    if (dateString == null) return '-';
    try {
      final date = DateTime.parse(dateString);
      final localDate = date.toLocal(); // Convert to local timezone
      return DateFormat('MMM dd, yyyy HH:mm').format(localDate);
    } catch (e) {
      return dateString;
    }
  }

  String _formatLocalDate(String dateString) {
    try {
      final date = DateTime.parse(dateString);
      final localDate = date.toLocal(); // Convert to local timezone
      return DateFormat('MMM dd, yyyy HH:mm').format(localDate);
    } catch (e) {
      return dateString;
    }
  }

  String _getStatusText(String status) {
    final l10n = AppLocalizations.of(context);
    if (l10n == null) return status;

    switch (status.toLowerCase()) {
      case 'open':
        return l10n.open;
      case 'in_progress':
        return l10n.inProgress;
      case 'resolved':
        return l10n.resolved;
      case 'closed':
        return l10n.closed;
      default:
        return status;
    }
  }

  void _scrollToBottomOnKeyboard() {
    // Listen to keyboard visibility changes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;
      if (keyboardHeight > 0 && _scrollController.hasClients) {
        // Keyboard is open, scroll to bottom
        Future.delayed(const Duration(milliseconds: 300), () {
          if (mounted && _scrollController.hasClients) {
            _scrollController.animateTo(
              _scrollController.position.maxScrollExtent,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
            );
          }
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    _scrollToBottomOnKeyboard(); // Check keyboard state on each build
    return GestureDetector(
      onTap: () {
        // Dismiss keyboard when tapping outside
        FocusScope.of(context).unfocus();
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        resizeToAvoidBottomInset: true,
        appBar: PreferredSize(
          preferredSize: Size(MediaQuery.of(context).size.width, 60.h),
          child: MAppBar(
            title: AppLocalizations.of(context)!.ticketDetails,
            leading: InkWell(
              onTap: () => Navigator.of(context).pop(),
              child: Icon(
                Icons.arrow_back,
                color: Colors.black,
                size: 25.r,
              ),
            ),
            actions: [
              if (_loading)
                Padding(
                  padding: EdgeInsets.only(right: 16.w),
                  child: SizedBox(
                    width: 20.r,
                    height: 20.r,
                    child: const CircularProgressIndicator(
                      strokeWidth: 2.0,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.black),
                    ),
                  ),
                )
              else
                IconButton(
                  onPressed: _loadTicketDetails,
                  icon: Icon(
                    Icons.refresh,
                    color: Colors.black,
                    size: 20.r,
                  ),
                ),
            ],
          ),
        ),
        body: Column(
          children: [
            // Main content area
            Expanded(
              child: SafeArea(
                child: SingleChildScrollView(
                  controller: _scrollController,
                  padding: EdgeInsets.all(16.w),
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Simple Header
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(20.w),
                        decoration: BoxDecoration(
                          color: Colors.grey[50],
                          borderRadius: BorderRadius.circular(12.r),
                          border: Border.all(color: Colors.grey[200]!),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Title
                            Text(
                              _ticket?.subject ?? l10n.noSubject,
                              style: TextStyle(
                                fontSize: 20.sp,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                            ),
                            SizedBox(height: 8.h),

                            // Ticket Number
                            Text(
                              '${l10n.ticketNumber}${_ticket?.ticketNumber ?? 'N/A'}',
                              style: TextStyle(
                                fontSize: 14.sp,
                                color: Colors.grey[600],
                              ),
                            ),
                            SizedBox(height: 16.h),

                            // Status and Priority Row
                            Row(
                              children: [
                                _buildSimpleBadge(
                                  _getStatusText(_ticket?.status ?? ''),
                                  _getStatusColor(_ticket?.status ?? ''),
                                ),
                                SizedBox(width: 12.w),
                                _buildSimpleBadge(
                                  _ticket?.priority ?? 'N/A',
                                  _getPriorityColor(_ticket?.priority ?? ''),
                                ),
                              ],
                            ),
                            SizedBox(height: 8.h),

                            // Created date on separate row to avoid overflow
                            Row(
                              children: [
                                Text(
                                  '${l10n.created}: ${_formatDate(_ticket?.createdAt)}',
                                  style: TextStyle(
                                    fontSize: 12.sp,
                                    color: Colors.grey[500],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: 20.h),

                      // Simple Information Cards
                      _buildSimpleInfoCard(
                        title: AppLocalizations.of(context)!.ticketType,
                        items: [
                          _buildSimpleInfoRow(
                              l10n.type, _ticket?.ticketType ?? 'N/A'),
                        ],
                      ),

                      SizedBox(height: 16.h),

                      _buildSimpleInfoCard(
                        title: AppLocalizations.of(context)!.firstName,
                        items: [
                          _buildSimpleInfoRow(
                              l10n.name,
                              userService.userDetails.firstname +
                                  ' ' +
                                  userService.userDetails.lastname),
                          _buildSimpleInfoRow(
                              l10n.email, userService.userDetails.email),
                          _buildSimpleInfoRow(
                              l10n.accountType, l10n.mobileUser),
                        ],
                      ),

                      SizedBox(height: 16.h),

                      _buildSimpleInfoCard(
                        title: AppLocalizations.of(context)!.assignedTo,
                        items: [
                          _buildSimpleInfoRow(l10n.assignedTo,
                              _ticket?.assignedTo?.name ?? l10n.unassigned),
                          _buildSimpleInfoRow(l10n.email,
                              _ticket?.assignedTo?.email ?? l10n.notApplicable),
                          _buildSimpleInfoRow(l10n.role, l10n.supportAgent),
                        ],
                      ),

                      SizedBox(height: 20.h),

                      // Ticket Description Section
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(20.w),
                        decoration: BoxDecoration(
                          color: Colors.grey[50],
                          borderRadius: BorderRadius.circular(12.r),
                          border: Border.all(color: Colors.grey[200]!),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Section header
                            Row(
                              children: [
                                Icon(Icons.description,
                                    color: theme.primaryColor, size: 20.r),
                                SizedBox(width: 8.w),
                                Text(
                                  AppLocalizations.of(context)!.description,
                                  style: TextStyle(
                                    fontSize: 16.sp,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.black87,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 16.h),

                            // Description text
                            Text(
                              _ticket?.description ??
                                  l10n.noDescriptionProvided,
                              style: TextStyle(
                                fontSize: 14.sp,
                                color: Colors.black87,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: 20.h),

                      // Original Ticket Attachments Section
                      if (_ticket?.attachments != null &&
                          _ticket!.attachments!.isNotEmpty) ...[
                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.all(20.w),
                          decoration: BoxDecoration(
                            color: Colors.grey[50],
                            borderRadius: BorderRadius.circular(12.r),
                            border: Border.all(color: Colors.grey[200]!),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Section header
                              Row(
                                children: [
                                  Icon(Icons.attach_file,
                                      color: theme.primaryColor, size: 20.r),
                                  SizedBox(width: 8.w),
                                  Text(
                                    'Original Attachments',
                                    style: TextStyle(
                                      fontSize: 16.sp,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.black87,
                                    ),
                                  ),
                                ],
                              ),
                              // Attachments grid
                              _buildAttachmentsGrid(_ticket!.attachments!),
                            ],
                          ),
                        ),
                        SizedBox(height: 20.h),
                      ],

                      // Messages Section
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(20.w),
                        decoration: BoxDecoration(
                          color: Colors.grey[50],
                          borderRadius: BorderRadius.circular(12.r),
                          border: Border.all(color: Colors.grey[200]!),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Section header
                            Row(
                              children: [
                                Icon(Icons.chat_bubble_outline,
                                    color: theme.primaryColor, size: 20.r),
                                SizedBox(width: 8.w),
                                Text(
                                  AppLocalizations.of(context)!.conversation,
                                  style: TextStyle(
                                    fontSize: 16.sp,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.black87,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 16.h),

                            // Messages list
                            if (_localMessages.isEmpty)
                              Container(
                                padding: EdgeInsets.all(16.w),
                                child: Center(
                                  child: Text(
                                    'No messages yet',
                                    style: TextStyle(
                                      fontSize: 14.sp,
                                      color: Colors.grey[500],
                                      fontStyle: FontStyle.italic,
                                    ),
                                  ),
                                ),
                              )
                            else
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Show messages count for debugging
                                  Padding(
                                    padding: EdgeInsets.only(bottom: 8.h),
                                    child: Text(
                                      'Messages (${_localMessages.length}):',
                                      style: TextStyle(
                                        fontSize: 12.sp,
                                        color: Colors.grey[600],
                                      ),
                                    ),
                                  ),
                                  ..._localMessages.map((message) {
                                    print(
                                        'Building message: ${message.message}'); // Debug log
                                    return _buildMessageBubble(
                                      message: message.message,
                                      senderName: message.senderName,
                                      timestamp:
                                          _formatLocalDate(message.timestamp),
                                      isCurrentUser: message.isCurrentUser,
                                      imagePath: message.imagePath,
                                      attachments: message.attachments,
                                    );
                                  }).toList(),
                                ],
                              )
                          ],
                        ),
                      ),

                      SizedBox(height: 20.h),
                    ],
                  ),
                ),
              ),
            ),

            // Input area - always visible at bottom
            if (!_isTicketResolved())
              Container(
                padding: EdgeInsets.all(16.w),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border(
                    top: BorderSide(color: Colors.grey[300]!),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 4,
                      offset: const Offset(0, -2),
                    ),
                  ],
                ),
                child: SafeArea(
                  top: false,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // File attachment display with thumbnail
                      if (_selectedFile != null)
                        Container(
                          width: double.infinity,
                          margin: EdgeInsets.only(bottom: 12.h),
                          padding: EdgeInsets.all(12.w),
                          decoration: BoxDecoration(
                            color: Colors.blue[50],
                            borderRadius: BorderRadius.circular(12.r),
                            border: Border.all(color: Colors.blue[200]!),
                          ),
                          child: Row(
                            children: [
                              // Thumbnail or icon
                              Container(
                                width: 50.w,
                                height: 50.h,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8.r),
                                  border: Border.all(color: Colors.blue[300]!),
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(8.r),
                                  child: _isImageFile(_selectedFileName!)
                                      ? Image.file(
                                          _selectedFile!,
                                          fit: BoxFit.cover,
                                          errorBuilder:
                                              (context, error, stackTrace) {
                                            return Container(
                                              color: Colors.blue[100],
                                              child: Icon(
                                                Icons.image,
                                                color: Colors.blue[600],
                                                size: 24.r,
                                              ),
                                            );
                                          },
                                        )
                                      : Container(
                                          color: Colors.blue[100],
                                          child: Icon(
                                            _getFileIcon(_selectedFileName!),
                                            color: Colors.blue[600],
                                            size: 24.r,
                                          ),
                                        ),
                                ),
                              ),
                              SizedBox(width: 12.w),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      _getFileSize(_selectedFile!),
                                      style: TextStyle(
                                        fontSize: 12.sp,
                                        color: Colors.blue[700],
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                onPressed: _removeFile,
                                icon: Icon(
                                  Icons.close,
                                  color: Colors.blue[600],
                                  size: 18.r,
                                ),
                                padding: EdgeInsets.zero,
                                constraints: BoxConstraints(
                                  minWidth: 24.w,
                                  minHeight: 24.h,
                                ),
                              ),
                            ],
                          ),
                        ),

                      // Input row
                      Row(
                        children: [
                          // Upload button
                          Container(
                            decoration: BoxDecoration(
                              color: _selectedFile != null
                                  ? Colors.blue[100]
                                  : Colors.grey[100],
                              borderRadius: BorderRadius.circular(25.r),
                              border: Border.all(
                                color: _selectedFile != null
                                    ? Colors.blue[300]!
                                    : Colors.grey[300]!,
                              ),
                            ),
                            child: Tooltip(
                              message: _selectedFile != null
                                  ? 'File selected: ${_selectedFileName ?? 'Unknown'}\nLong press to change file'
                                  : 'Attach file (optional)',
                              child: GestureDetector(
                                onLongPress:
                                    _selectedFile != null ? _pickFile : null,
                                child: IconButton(
                                  onPressed: _pickFile,
                                  icon: Icon(
                                    _selectedFile != null
                                        ? Icons.attachment
                                        : Icons.attach_file,
                                    color: _selectedFile != null
                                        ? Colors.blue[600]
                                        : Colors.grey[600],
                                    size: 20.r,
                                  ),
                                  padding: EdgeInsets.all(12.w),
                                ),
                              ),
                            ),
                          ),
                          SizedBox(width: 12.w),

                          // Response text field
                          Expanded(
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.grey[100],
                                borderRadius: BorderRadius.circular(25.r),
                                border: Border.all(color: Colors.grey[300]!),
                              ),
                              child: TextField(
                                controller: _responseController,
                                focusNode: _textFieldFocusNode,
                                maxLines: null,
                                textInputAction: TextInputAction.done,
                                onSubmitted: (_) {
                                  // if (_canSend() && !_sending) {
                                  //   _sendResponse();
                                  // }
                                },
                                onTap: () {
                                  // Scroll to bottom when text field is tapped to ensure visibility
                                  Future.delayed(
                                      const Duration(milliseconds: 500), () {
                                    if (mounted &&
                                        _scrollController.hasClients) {
                                      _scrollController.animateTo(
                                        _scrollController
                                            .position.maxScrollExtent,
                                        duration:
                                            const Duration(milliseconds: 300),
                                        curve: Curves.easeInOut,
                                      );
                                    }
                                  });
                                },
                                onChanged: (value) {
                                  setState(() {
                                    _responseController.text = value;
                                    _canSend();
                                  });
                                },
                                decoration: InputDecoration(
                                  hintText: 'Type your message...',
                                  hintStyle: TextStyle(
                                    color: Colors.grey[500],
                                    fontSize: 14.sp,
                                  ),
                                  border: InputBorder.none,
                                  contentPadding: EdgeInsets.symmetric(
                                    horizontal: 20.w,
                                    vertical: 12.h,
                                  ),
                                ),
                                style: TextStyle(fontSize: 14.sp),
                              ),
                            ),
                          ),
                          SizedBox(width: 12.w),

                          // Send button - WhatsApp style
                          Container(
                            decoration: BoxDecoration(
                              color: (_sending || !_canSend())
                                  ? Colors.grey[400]
                                  : theme.primaryColor,
                              borderRadius: BorderRadius.circular(25.r),
                              boxShadow: (_sending || !_canSend())
                                  ? null
                                  : [
                                      BoxShadow(
                                        color:
                                            theme.primaryColor.withOpacity(0.3),
                                        blurRadius: 6,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                            ),
                            child: Tooltip(
                              message: _sending
                                  ? 'Sending...'
                                  : !_canSend()
                                      ? 'Enter a message to send'
                                      : 'Send message',
                              child: IconButton(
                                onPressed: (_sending || !_canSend())
                                    ? null
                                    : () {
                                        // Dismiss keyboard and send message
                                        FocusScope.of(context).unfocus();
                                        _sendResponse();
                                      },
                                icon: _sending
                                    ? SizedBox(
                                        width: 20.r,
                                        height: 20.r,
                                        child: const CircularProgressIndicator(
                                          strokeWidth: 2.0,
                                          valueColor:
                                              AlwaysStoppedAnimation<Color>(
                                                  Colors.white),
                                        ),
                                      )
                                    : Icon(Icons.send,
                                        color: Colors.white, size: 20.r),
                                padding: EdgeInsets.all(12.w),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // Simple badge for status and priority
  Widget _buildSimpleBadge(String text, Color color) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: color, width: 1),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w600,
          fontSize: 12.sp,
        ),
      ),
    );
  }

  // Simple info card
  Widget _buildSimpleInfoCard({
    required String title,
    required List<Widget> items,
    Widget? actionButton,
  }) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
              if (actionButton != null) ...[
                const Spacer(),
                actionButton,
              ],
            ],
          ),
          SizedBox(height: 16.h),
          ...items,
        ],
      ),
    );
  }

  // Simple info row
  Widget _buildSimpleInfoRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100.w,
            child: Text(
              '$label:',
              style: TextStyle(
                fontSize: 13.sp,
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 13.sp,
                color: Colors.black87,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Build WhatsApp-style message bubble
  Widget _buildMessageBubble({
    required String message,
    required String senderName,
    required String timestamp,
    required bool isCurrentUser,
    String? imagePath,
    List<Attachments>? attachments,
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: 16.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment:
            isCurrentUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        children: [
          if (!isCurrentUser) ...[
            // Avatar for other users (left side)
            CircleAvatar(
              radius: 16.r,
              backgroundColor: Colors.grey[400],
              child: Text(
                senderName.isNotEmpty ? senderName[0].toUpperCase() : 'U',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 12.sp,
                ),
              ),
            ),
            SizedBox(width: 8.w),
          ],

          // Message bubble
          Flexible(
            child: Container(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.of(context).size.width * 0.75,
              ),
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
              decoration: BoxDecoration(
                color: isCurrentUser ? const Color(0xFFDCF8C6) : Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(isCurrentUser ? 16.r : 4.r),
                  topRight: Radius.circular(isCurrentUser ? 4.r : 16.r),
                  bottomLeft: Radius.circular(isCurrentUser ? 16.r : 4.r),
                  bottomRight: Radius.circular(isCurrentUser ? 4.r : 16.r),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 2,
                    offset: const Offset(0, 1),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Show multiple attachments if available
                  if (attachments != null && attachments.isNotEmpty) ...[
                    _buildAttachmentsGrid(attachments),
                    SizedBox(height: 8.h),
                  ] else if (imagePath != null) ...[
                    // Fallback to single image for backward compatibility
                    Container(
                      width: double.infinity,
                      height: 200.h,
                      margin: EdgeInsets.only(bottom: 8.h),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8.r),
                        border: Border.all(color: Colors.grey[300]!),
                      ),
                      child: GestureDetector(
                        onTap: () => _isPdfUrl(imagePath)
                            ? _openPdfViewer(imagePath)
                            : _openImageViewer(imagePath),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8.r),
                          child: _isPdfUrl(imagePath)
                              ? _buildPdfPlaceholder()
                              : _isNetworkImage(imagePath)
                                  ? Image.network(
                                      imagePath,
                                      fit: BoxFit.cover,
                                      loadingBuilder:
                                          (context, child, loadingProgress) {
                                        if (loadingProgress == null)
                                          return child;
                                        return Container(
                                          color: Colors.grey[200],
                                          child: Center(
                                            child: CircularProgressIndicator(
                                              value: loadingProgress
                                                          .expectedTotalBytes !=
                                                      null
                                                  ? loadingProgress
                                                          .cumulativeBytesLoaded /
                                                      loadingProgress
                                                          .expectedTotalBytes!
                                                  : null,
                                            ),
                                          ),
                                        );
                                      },
                                      errorBuilder:
                                          (context, error, stackTrace) {
                                        return Container(
                                          color: Colors.grey[200],
                                          child: Icon(
                                            Icons.image_not_supported,
                                            color: Colors.grey[400],
                                            size: 40.r,
                                          ),
                                        );
                                      },
                                    )
                                  : Image.file(
                                      File(imagePath),
                                      fit: BoxFit.cover,
                                      errorBuilder:
                                          (context, error, stackTrace) {
                                        return Container(
                                          color: Colors.grey[200],
                                          child: Icon(
                                            Icons.image_not_supported,
                                            color: Colors.grey[400],
                                            size: 40.r,
                                          ),
                                        );
                                      },
                                    ),
                        ),
                      ),
                    ),
                  ],

                  // Message text
                  if (message.isNotEmpty) ...[
                    Text(
                      message,
                      style: TextStyle(
                        fontSize: 14.sp,
                        color: Colors.black87,
                        height: 1.3,
                      ),
                    ),
                    SizedBox(height: 4.h),
                  ],

                  // Time and status row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        timestamp,
                        style: TextStyle(
                          fontSize: 11.sp,
                          color: Colors.grey[600],
                        ),
                      ),
                      if (isCurrentUser) ...[
                        SizedBox(width: 4.w),
                        Icon(
                          Icons.done_all,
                          size: 14.r,
                          color: Colors.blue[600],
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),

          if (isCurrentUser) ...[
            SizedBox(width: 8.w),
            // Avatar for current user (right side)
            CircleAvatar(
              radius: 16.r,
              backgroundColor: theme.primaryColor,
              child: Text(
                senderName[0].toUpperCase(),
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 12.sp,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  @override
  void dispose() {
    _responseController.dispose();
    _scrollController.dispose();
    _textFieldFocusNode.dispose();
    super.dispose();
  }
}

// Full screen image viewer
class ImageViewerPage extends StatelessWidget {
  final String imagePath;

  const ImageViewerPage({Key? key, required this.imagePath}) : super(key: key);

  bool _isNetworkImage(String imagePath) {
    return imagePath.startsWith('http://') || imagePath.startsWith('https://');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Center(
        child: InteractiveViewer(
          panEnabled: true,
          boundaryMargin: const EdgeInsets.all(20),
          minScale: 0.5,
          maxScale: 3.0,
          child: _isNetworkImage(imagePath)
              ? Image.network(
                  imagePath,
                  fit: BoxFit.contain,
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return Center(
                      child: CircularProgressIndicator(
                        value: loadingProgress.expectedTotalBytes != null
                            ? loadingProgress.cumulativeBytesLoaded /
                                loadingProgress.expectedTotalBytes!
                            : null,
                        valueColor:
                            const AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    );
                  },
                  errorBuilder: (context, error, stackTrace) {
                    return const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.image_not_supported,
                            color: Colors.white54,
                            size: 64,
                          ),
                          SizedBox(height: 16),
                          Text(
                            'Failed to load image',
                            style: TextStyle(color: Colors.white54),
                          ),
                        ],
                      ),
                    );
                  },
                )
              : Image.file(
                  File(imagePath),
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) {
                    return const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.image_not_supported,
                            color: Colors.white54,
                            size: 64,
                          ),
                          SizedBox(height: 16),
                          Text(
                            'Failed to load image',
                            style: TextStyle(color: Colors.white54),
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
      ),
    );
  }
}
