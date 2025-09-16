import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:file_picker/file_picker.dart';
import 'package:siopay/common.dart';
import 'package:siopay/models/transaction.dart';
import 'package:siopay/network/network_result.dart';
import 'package:siopay/support/ticket_history_page.dart';
import 'package:siopay/utils/utils.dart';
import 'package:siopay/widgets/m_app_bar.dart';
import 'package:siopay/l10n/app_localizations.dart';

class SupportPage extends StatefulWidget {
  final TransactionResponse? transaction;

  const SupportPage({super.key, this.transaction});

  @override
  State<SupportPage> createState() => _SupportPageState();
}

class _SupportPageState extends State<SupportPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _subjectController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _transactionIdController =
      TextEditingController();

  bool _submitting = false;
  String _selectedTicketType = 'general';
  String _selectedPriority = 'medium';
  List<File> _attachments = [];

  late List<String> _ticketTypes;
  final List<String> _priorities = ['low', 'medium', 'high', 'urgent'];

  @override
  void initState() {
    super.initState();
    _ticketTypes = widget.transaction != null
        ? ["kyc", "account", "general"]
        : ["general"];

    _prefillUserDetails();
    _prefillTransactionDetails();
  }

  void _prefillUserDetails() {
    final userDetails = userService.userDetails;
    _nameController.text = '${userDetails.firstname} ${userDetails.lastname}';
    _emailController.text = userDetails.email;
  }

  void _prefillTransactionDetails() {
    if (widget.transaction != null) {
      _transactionIdController.text =
          widget.transaction!.data?.uniqueTransactionId?.toString() ?? '';
      _selectedTicketType =
          'account'; // Changed from 'transaction' to 'account' since 'transaction' is not in the list
      // Note: We can't use l10n here as context is not available in initState
      // This will be set when the widget builds
    } else {
      // When no transaction (like from Contact Us), set to general
      _selectedTicketType = 'general';
    }
  }

  String _getLocalizedTicketType(String type, AppLocalizations l10n) {
    switch (type) {
      case 'kyc':
        return l10n.kyc;
      case 'account':
        return l10n.account;
      case 'general':
        return l10n.general;
      default:
        return type.toUpperCase();
    }
  }

  String _getLocalizedPriority(String priority, AppLocalizations l10n) {
    switch (priority) {
      case 'low':
        return l10n.low;
      case 'medium':
        return l10n.medium;
      case 'high':
        return l10n.high;
      case 'urgent':
        return l10n.urgent;
      default:
        return priority.toUpperCase();
    }
  }

  // File picker methods
  Future<void> _pickAttachment() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'doc', 'docx', 'txt', 'jpg', 'jpeg', 'png'],
        allowMultiple: true,
      );

      if (result != null) {
        List<File> files = result.paths.map((path) => File(path!)).toList();

        // Check file size (max 1MB per file)
        bool hasOversizedFile = false;
        const int maxFileSizeInBytes = 1024 * 1024; // 1MB in bytes

        for (File file in files) {
          int fileSizeInBytes = await file.length();
          if (fileSizeInBytes > maxFileSizeInBytes) {
            hasOversizedFile = true;
            print(
                'File too large: ${file.path} - ${fileSizeInBytes} bytes (${(fileSizeInBytes / (1024 * 1024)).toStringAsFixed(2)} MB)');
            break;
          }
        }

        if (hasOversizedFile) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('File size should be less than 1MB')),
            );
          }
          return;
        }

        // Check total number of attachments (max 5 files)
        if (_attachments.length + files.length > 5) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Maximum 5 files allowed')),
            );
          }
          return;
        }

        setState(() {
          _attachments.addAll(files);
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error picking file')),
        );
      }
    }
  }

  void _removeAttachment(int index) {
    setState(() {
      _attachments.removeAt(index);
    });
  }

  String _getFileExtension(String fileName) {
    return fileName.split('.').last.toLowerCase();
  }

  IconData _getFileIcon(String extension) {
    switch (extension) {
      case 'pdf':
        return Icons.picture_as_pdf;
      case 'doc':
      case 'docx':
        return Icons.description;
      case 'txt':
        return Icons.text_snippet;
      case 'jpg':
      case 'jpeg':
      case 'png':
        return Icons.image;
      default:
        return Icons.attach_file;
    }
  }

  void _submitSupportTicket() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _submitting = true);

    final l10n = AppLocalizations.of(context)!;

    try {
      final result = await transferService.submitSupportTicket(
        subject: _subjectController.text.trim(),
        description: _descriptionController.text.trim(),
        ticketType: _selectedTicketType,
        priority: _selectedPriority,
        transactionId:
            widget.transaction != null ? widget.transaction?.id.toString() : 0,
        attachmentPaths: _attachments.map((file) => file.path).toList(),
        //  _transactionIdController.text.trim().isEmpty
        //     ? null
        //     : _transactionIdController.text.trim(),
      );

      if (result is SuccessState) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.supportTicketSubmittedSuccessfully)),
        );
        Navigator.pop(context);
      } else if (result is ErrorState) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result.msg.toString())),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.anErrorOccurredPleaseTryAgain)),
      );
    } finally {
      setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    // Set the subject text if we have a transaction and it hasn't been set yet
    if (widget.transaction != null && _subjectController.text.isEmpty) {
      _subjectController.text =
          '${l10n.issueWithTransaction} #${widget.transaction!.id}';
    }

    return Scaffold(
      backgroundColor: Colors.white,
      resizeToAvoidBottomInset: true,
      appBar: PreferredSize(
        preferredSize: Size(MediaQuery.of(context).size.width, 60.h),
        child: MAppBar(
          title: AppLocalizations.of(context)!.support,
          leading: InkWell(
            onTap: () => Navigator.of(context).pop(),
            child: Icon(
              Icons.arrow_back,
              color: Colors.black,
              size: 25.r,
            ),
          ),
          actions: [
            IconButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const TicketHistoryPage(),
                  ),
                );
              },
              icon: Icon(Icons.history, color: theme.primaryColor),
            ),
          ],
        ),
      ),
      body: SafeArea(
        bottom: true,
        child: SingleChildScrollView(
          padding: EdgeInsets.all(16.w),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Transaction Information (if available)
                if (widget.transaction != null) ...[
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(16.w),
                    decoration: BoxDecoration(
                      color: theme.primaryColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8.r),
                      border: Border.all(
                        color: theme.primaryColor.withOpacity(0.3),
                        width: 1,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.receipt_long,
                              color: theme.primaryColor,
                              size: 20.r,
                            ),
                            SizedBox(width: 8.w),
                            Text(
                              l10n.transactionDetails,
                              style: TextStyle(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w600,
                                color: theme.primaryColor,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 8.h),
                        Text(
                          '${l10n.service}: ${widget.transaction!.data?.service?.name?.toTitleCase() ?? widget.transaction!.data?.transactionType?.toTitleCase() ?? l10n.unknownService} (ID: ${widget.transaction!.id})',
                          style: TextStyle(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w500,
                            color: Colors.black87,
                          ),
                        ),
                        if (widget.transaction!.data?.createdAt != null) ...[
                          SizedBox(height: 4.h),
                          Text(
                            '${l10n.date}: ${DateFormat('dd MMM yyyy, h:mm a').format(widget.transaction!.data!.createdAt!)}',
                            style: TextStyle(
                              fontSize: 12.sp,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  SizedBox(height: 20.h),
                ],

                // Ticket Type Dropdown
                Text(
                  '${AppLocalizations.of(context)!.ticketType} *',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                ),
                SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: _selectedTicketType,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8)),
                    filled: true,
                    fillColor: Colors.grey[100],
                    contentPadding:
                        EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                  ),
                  items: _ticketTypes.map((String type) {
                    return DropdownMenuItem<String>(
                      value: type,
                      child: Text(_getLocalizedTicketType(type, l10n)),
                    );
                  }).toList(),
                  onChanged: (String? newValue) {
                    setState(() {
                      _selectedTicketType = newValue!;
                    });
                  },
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return l10n.pleaseSelectTicketType;
                    }
                    return null;
                  },
                ),
                SizedBox(height: 16),

                // Priority Dropdown
                Text(
                  '${AppLocalizations.of(context)!.priority} *',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                ),
                SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: _selectedPriority,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8)),
                    filled: true,
                    fillColor: Colors.grey[100],
                    contentPadding:
                        EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                  ),
                  items: _priorities.map((String priority) {
                    return DropdownMenuItem<String>(
                      value: priority,
                      child: Text(_getLocalizedPriority(priority, l10n)),
                    );
                  }).toList(),
                  onChanged: (String? newValue) {
                    setState(() {
                      _selectedPriority = newValue!;
                    });
                  },
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return l10n.pleaseSelectPriority;
                    }
                    return null;
                  },
                ),
                SizedBox(height: 16),

                // Name Field (Read-only)
                Text(
                  '${AppLocalizations.of(context)!.firstName} *',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                ),
                SizedBox(height: 8),
                TextFormField(
                  controller: _nameController,
                  readOnly: true,
                  enabled: false,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8)),
                    filled: true,
                    fillColor: Colors.grey[200],
                    contentPadding:
                        EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                  ),
                ),
                SizedBox(height: 16),

                // Email Field (Read-only)
                Text(
                  '${AppLocalizations.of(context)!.email} *',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                ),
                SizedBox(height: 8),
                TextFormField(
                  controller: _emailController,
                  readOnly: true,
                  enabled: false,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8)),
                    filled: true,
                    fillColor: Colors.grey[200],
                    contentPadding:
                        EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                  ),
                ),
                SizedBox(height: 16),

                // Subject Field
                Text(
                  '${AppLocalizations.of(context)!.subject} *',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                ),
                SizedBox(height: 8),
                TextFormField(
                  controller: _subjectController,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return l10n.pleaseEnterSubject;
                    }
                    return null;
                  },
                  decoration: InputDecoration(
                    hintText: 'Enter your subject here...',
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8)),
                    filled: true,
                    fillColor: Colors.grey[100],
                    contentPadding:
                        EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                  ),
                ),
                SizedBox(height: 16),

                // Description Field
                Text(
                  '${AppLocalizations.of(context)!.description} *',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                ),
                SizedBox(height: 8),
                TextFormField(
                  controller: _descriptionController,
                  minLines: 4,
                  maxLines: 6,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return l10n.pleaseEnterDescription;
                    }
                    return null;
                  },
                  decoration: InputDecoration(
                    hintText: l10n.pleaseDescribeIssueDetail,
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8)),
                    filled: true,
                    fillColor: Colors.grey[100],
                    contentPadding:
                        EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                  ),
                ),
                SizedBox(height: 16),

                // Attachment Section
                Text(
                  'Attachments (Optional)',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                ),
                SizedBox(height: 8),

                // Display selected attachments
                if (_attachments.isNotEmpty) ...[
                  Container(
                    constraints: BoxConstraints(maxHeight: 200),
                    child: ListView.builder(
                      shrinkWrap: true,
                      itemCount: _attachments.length,
                      itemBuilder: (context, index) {
                        final file = _attachments[index];
                        final fileName = file.path.split('/').last;
                        final extension = _getFileExtension(fileName);
                        final fileIcon = _getFileIcon(extension);

                        return Container(
                          margin: EdgeInsets.only(bottom: 8),
                          padding: EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            border:
                                Border.all(color: Colors.grey.withOpacity(0.3)),
                            borderRadius: BorderRadius.circular(8),
                            color: Colors.grey[50],
                          ),
                          child: Row(
                            children: [
                              Icon(fileIcon,
                                  color: theme.primaryColor, size: 20),
                              SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      fileName,
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    FutureBuilder<int>(
                                      future: file.length(),
                                      builder: (context, snapshot) {
                                        if (snapshot.hasData) {
                                          final sizeInKB =
                                              snapshot.data! ~/ 1024;
                                          final sizeInMB = sizeInKB / 1024;
                                          final displaySize = sizeInMB >= 1
                                              ? '${sizeInMB.toStringAsFixed(1)} MB'
                                              : '$sizeInKB KB';
                                          return Text(
                                            displaySize,
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: Colors.grey[600],
                                            ),
                                          );
                                        }
                                        return SizedBox();
                                      },
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                icon: Icon(Icons.close,
                                    color: Colors.red, size: 20),
                                onPressed: () => _removeAttachment(index),
                                constraints: BoxConstraints(
                                  minWidth: 32,
                                  minHeight: 32,
                                ),
                                padding: EdgeInsets.zero,
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                  SizedBox(height: 8),
                ],

                // Add attachment button
                if (_attachments.length < 5) ...[
                  ElevatedButton.icon(
                    onPressed: _pickAttachment,
                    icon: Icon(Icons.attach_file, size: 18),
                    label: Text('Add Attachment'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.grey[200],
                      foregroundColor: Colors.black87,
                      elevation: 0,
                      padding:
                          EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                        side: BorderSide(color: Colors.grey.withOpacity(0.3)),
                      ),
                    ),
                  ),
                  SizedBox(height: 8),
                ],

                // File format info
                Text(
                  'Max 1MB each',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
                SizedBox(height: 24),

                // Submit Button
                SizedBox(
                  height: 48,
                  child: ElevatedButton(
                    onPressed: _submitting ? null : _submitSupportTicket,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: theme.primaryColor,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: _submitting
                        ? SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.0,
                              valueColor:
                                  AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                        : Text(
                            AppLocalizations.of(context)!.submitTicket,
                            style: TextStyle(
                                fontSize: 16, fontWeight: FontWeight.w600),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _subjectController.dispose();
    _descriptionController.dispose();
    _transactionIdController.dispose();
    super.dispose();
  }
}
