import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import '../../data/models/employee_document_model.dart';
import '../../data/repositories/employee_repository_impl.dart';
import '../../../../core/network/api_client.dart';

class EmployeeDocumentsPage extends StatefulWidget {
  final String employeeId;

  const EmployeeDocumentsPage({
    Key? key,
    required this.employeeId,
  }) : super(key: key);

  @override
  State<EmployeeDocumentsPage> createState() => _EmployeeDocumentsPageState();
}

class _EmployeeDocumentsPageState extends State<EmployeeDocumentsPage> {
  late final EmployeeRepositoryImpl _repository;
  
  List<EmployeeDocumentModel> _documents = [];
  bool _isLoading = false;
  String? _selectedType;

  final List<String> _documentTypes = [
    'aadhar',
    'pan',
    'certificate',
    'degree',
    'experience',
    'photo_id',
    'address_proof',
    'bank_details',
    'other',
  ];

  @override
  void initState() {
    super.initState();
    _repository = EmployeeRepositoryImpl(apiClient: ApiClient());
    _loadDocuments();
  }

  Future<void> _loadDocuments() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final documents = await _repository.getDocuments(
        widget.employeeId,
        documentType: _selectedType,
      );

      setState(() {
        _documents = documents;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading documents: $e')),
        );
      }
    }
  }

  Future<void> _uploadDocument() async {
    // Pick file
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png', 'doc', 'docx'],
    );

    if (result == null) return;

    final file = result.files.first;
    
    // Show dialog to select document type
    final documentType = await showDialog<String>(
      context: context,
      builder: (context) => _DocumentTypeDialog(types: _documentTypes),
    );

    if (documentType == null) return;

    // Show loading
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    try {
      await _repository.uploadDocument(
        employeeId: widget.employeeId,
        documentType: documentType,
        documentName: file.name,
        filePath: file.path!,
      );

      if (mounted) {
        Navigator.pop(context); // Close loading dialog
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Document uploaded successfully')),
        );
        _loadDocuments();
      }
    } catch (e) {
      if (mounted) {
        Navigator.pop(context); // Close loading dialog
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error uploading document: $e')),
        );
      }
    }
  }

  Future<void> _deleteDocument(EmployeeDocumentModel document) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Document'),
        content: Text('Are you sure you want to delete ${document.documentName}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await _repository.deleteDocument(document.id);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Document deleted')),
        );
        _loadDocuments();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error deleting document: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Documents'),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.filter_list),
            onSelected: (value) {
              setState(() {
                _selectedType = value == 'all' ? null : value;
              });
              _loadDocuments();
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'all',
                child: Text('All Documents'),
              ),
              const PopupMenuDivider(),
              ..._documentTypes.map((type) => PopupMenuItem(
                value: type,
                child: Text(_getDocumentTypeLabel(type)),
              )),
            ],
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _documents.isEmpty
              ? _buildEmptyState()
              : _buildDocumentsList(),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _uploadDocument,
        icon: const Icon(Icons.upload_file),
        label: const Text('Upload'),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.description_outlined,
            size: 64,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'No documents uploaded',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Upload your documents to get started',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[500],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDocumentsList() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _documents.length,
      itemBuilder: (context, index) {
        final document = _documents[index];
        
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            leading: _buildDocumentIcon(document.documentType),
            title: Text(
              document.documentName,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                Text(document.documentTypeLabel),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Text(
                      document.fileSizeFormatted,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (document.isVerified)
                      Row(
                        children: [
                          Icon(
                            Icons.verified,
                            size: 14,
                            color: Colors.green,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Verified',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.green,
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ],
            ),
            trailing: PopupMenuButton(
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'view',
                  child: Row(
                    children: [
                      Icon(Icons.visibility),
                      SizedBox(width: 8),
                      Text('View'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'download',
                  child: Row(
                    children: [
                      Icon(Icons.download),
                      SizedBox(width: 8),
                      Text('Download'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'delete',
                  child: Row(
                    children: [
                      Icon(Icons.delete, color: Colors.red),
                      SizedBox(width: 8),
                      Text('Delete', style: TextStyle(color: Colors.red)),
                    ],
                  ),
                ),
              ],
              onSelected: (value) {
                switch (value) {
                  case 'view':
                    // TODO: Open document viewer
                    break;
                  case 'download':
                    // TODO: Download document
                    break;
                  case 'delete':
                    _deleteDocument(document);
                    break;
                }
              },
            ),
          ),
        );
      },
    );
  }

  Widget _buildDocumentIcon(String type) {
    IconData icon;
    Color color;

    switch (type) {
      case 'aadhar':
      case 'pan':
        icon = Icons.credit_card;
        color = Colors.blue;
        break;
      case 'certificate':
      case 'degree':
        icon = Icons.school;
        color = Colors.purple;
        break;
      case 'experience':
        icon = Icons.work;
        color = Colors.orange;
        break;
      case 'photo_id':
        icon = Icons.badge;
        color = Colors.green;
        break;
      default:
        icon = Icons.description;
        color = Colors.grey;
    }

    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(icon, color: color),
    );
  }

  String _getDocumentTypeLabel(String type) {
    switch (type) {
      case 'aadhar':
        return 'Aadhar Card';
      case 'pan':
        return 'PAN Card';
      case 'certificate':
        return 'Certificate';
      case 'degree':
        return 'Degree';
      case 'experience':
        return 'Experience Letter';
      case 'photo_id':
        return 'Photo ID';
      case 'address_proof':
        return 'Address Proof';
      case 'bank_details':
        return 'Bank Details';
      default:
        return 'Other';
    }
  }
}

class _DocumentTypeDialog extends StatelessWidget {
  final List<String> types;

  const _DocumentTypeDialog({required this.types});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Select Document Type'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: types.map((type) {
            return ListTile(
              title: Text(_getLabel(type)),
              onTap: () => Navigator.pop(context, type),
            );
          }).toList(),
        ),
      ),
    );
  }

  String _getLabel(String type) {
    switch (type) {
      case 'aadhar':
        return 'Aadhar Card';
      case 'pan':
        return 'PAN Card';
      case 'certificate':
        return 'Certificate';
      case 'degree':
        return 'Degree';
      case 'experience':
        return 'Experience Letter';
      case 'photo_id':
        return 'Photo ID';
      case 'address_proof':
        return 'Address Proof';
      case 'bank_details':
        return 'Bank Details';
      default:
        return 'Other';
    }
  }
}
