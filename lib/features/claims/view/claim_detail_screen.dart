import 'package:e_claim/features/claims/controller/claim_provider.dart';
import 'package:e_claim/features/claims/model/claims.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

class ClaimDetailScreen extends ConsumerWidget {
  final ExpenseClaim claim;

  const ClaimDetailScreen({super.key, required this.claim});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final attachmentsAsync = ref.watch(claimAttachmentsProvider(claim.id!));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Claim Details'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Status Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Status',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: claim.statusColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: claim.statusColor),
                        ),
                        child: Text(
                          claim.statusText,
                          style: TextStyle(
                            color: claim.statusColor,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (claim.status != ClaimStatus.pending && claim.approverName != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      '${claim.statusText} by ${claim.approverName}',
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 14,
                      ),
                    ),
                    if (claim.approvedAt != null)
                      Text(
                        DateFormat('MMM dd, yyyy \'at\' HH:mm').format(claim.approvedAt!),
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 14,
                        ),
                      ),
                    if (claim.approvalNotes != null && claim.approvalNotes!.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.grey[100],
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Notes:',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: Colors.grey[700],
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              claim.approvalNotes!,
                              style: TextStyle(color: Colors.grey[700]),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Claim Details Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Claim Information',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 16),
                  _buildDetailRow('Title', claim.title),
                  _buildDetailRow('Amount', '\$${claim.amount.toStringAsFixed(2)}'),
                  _buildDetailRow('Category', claim.category),
                  _buildDetailRow('Expense Date', DateFormat('MMMM dd, yyyy').format(claim.expenseDate)),
                  _buildDetailRow('Submitted', DateFormat('MMMM dd, yyyy \'at\' HH:mm').format(claim.createdAt)),
                  if (claim.description != null && claim.description!.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Text(
                      'Description',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Colors.grey[700],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      claim.description!,
                      style: TextStyle(color: Colors.grey[700]),
                    ),
                  ],
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Attachments Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Attachments',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 16),
                  attachmentsAsync.when(
                    data: (attachments) {
                      print("Attachments fetched: ${attachments.length}");
                      for (var a in attachments) {
                        print("Attachment -> ${a.fileName}, path: ${a.filePath}");
                      }

                      if (attachments.isEmpty) {
                        return Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              children: [
                                Icon(
                                  Icons.attach_file,
                                  size: 48,
                                  color: Colors.grey[400],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'No attachments',
                                  style: TextStyle(
                                    color: Colors.grey[600],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }

                      return Column(
                        children: attachments.map((attachment) {
                          return Card(
                            margin: const EdgeInsets.only(bottom: 8),
                            child: ListTile(
                              leading: _getFileIcon(attachment.fileName),
                              title: Text(attachment.fileName),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (attachment.fileSize != null) Text('${(attachment.fileSize! / 1024).toStringAsFixed(1)} KB'),
                                  Text(
                                    'Uploaded ${DateFormat('MMM dd, yyyy').format(attachment.uploadedAt)}',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                ],
                              ),
                              trailing: IconButton(
                                icon: const Icon(Icons.download),
                                onPressed: () => _downloadAttachment(ref, attachment),
                              ),
                            ),
                          );
                        }).toList(),
                      );
                    },
                    loading: () => const Center(child: CircularProgressIndicator()),
                    error: (error, stack) => Center(
                      child: Text('Error loading attachments: $error'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              '$label:',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: Colors.grey[700],
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(color: Colors.grey[700]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _getFileIcon(String fileName) {
    final extension = fileName.split('.').last.toLowerCase();

    switch (extension) {
      case 'pdf':
        return const Icon(Icons.picture_as_pdf, color: Colors.red);
      case 'jpg':
      case 'jpeg':
      case 'png':
        return const Icon(Icons.image, color: Colors.blue);
      case 'doc':
      case 'docx':
        return const Icon(Icons.description, color: Colors.blue);
      default:
        return const Icon(Icons.attach_file, color: Colors.grey);
    }
  }

  Future<void> _downloadAttachment(WidgetRef ref, ClaimAttachment attachment) async {
    try {
      final claimsService = ref.read(claimsServiceProvider);
      final url = await claimsService.getAttachmentUrl(attachment.filePath);
      debugPrint("Download URL: $url");
      // Here you would typically open the URL in a browser or download the file
      // For simplicity, we'll just show a snackbar with the URL
      if (ref.context.mounted) {
        ScaffoldMessenger.of(ref.context).showSnackBar(
          SnackBar(
            content: Text('Download URL generated for ${attachment.fileName}'),
            action: SnackBarAction(
              label: 'Copy',
              onPressed: () {
                // Copy URL to clipboard or open in browser
              },
            ),
          ),
        );
      }
    } catch (error) {
      if (ref.context.mounted) {
        ScaffoldMessenger.of(ref.context).showSnackBar(
          SnackBar(
            content: Text('Error downloading file: $error'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}
