import 'package:flutter/material.dart';
import 'DashboardPage.dart';
import 'bonus_page.dart';
import 'bonus_page_rider.dart';
import 'login_page.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:url_launcher/url_launcher.dart';
class AcceptDriverPage extends StatefulWidget {
  const AcceptDriverPage({super.key});

  @override
  State<AcceptDriverPage> createState() => _AcceptDriverPageState();
}

class _AcceptDriverPageState extends State<AcceptDriverPage> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = "";
  int _currentPage = 1;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Widget _buildSidebar(BuildContext context) {
    return Container(
      width: 260,
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 30),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2952FF),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.admin_panel_settings, color: Colors.white),
                ),
                const SizedBox(width: 12),
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Admin System', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    Text('Management Portal', style: TextStyle(color: Colors.grey, fontSize: 12)),
                  ],
                )
              ],
            ),
          ),
          const SizedBox(height: 40),
          
          _SidebarItem(icon: Icons.dashboard_outlined, title: 'Dashboard', context: context),
          _SidebarItem(icon: Icons.card_giftcard, title: 'Driver Bonuses', context: context),
          _SidebarItem(icon: Icons.discount, title: 'Rider Discounts', context: context),
          _SidebarItem(icon: Icons.verified_user, title: 'Pending Verifications', isActive: true, context: context),
          
          const Spacer(),
          const Divider(),
          InkWell(
            onTap: () {
              Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginScreen()));
            },
            child: const Padding(
              padding: EdgeInsets.all(20.0),
              child: Row(
                children: [
                  Icon(Icons.logout, color: Colors.red),
                  SizedBox(width: 12),
                  Text('Logout', style: TextStyle(color: Colors.red, fontWeight: FontWeight.w600)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    bool isDesktop = MediaQuery.of(context).size.width >= 1024;
    return Scaffold(
      appBar: isDesktop
          ? null
          : AppBar(
              title: const Text("Pending Verifications", style: TextStyle(color: Colors.black)),
              backgroundColor: Colors.white,
              iconTheme: const IconThemeData(color: Colors.black),
              elevation: 0,
            ),
      drawer: isDesktop ? null : Drawer(child: _buildSidebar(context)),
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (isDesktop) _buildSidebar(context),

          // Main Content Area
          Expanded(
            child: Column(
              children: [
                // Top App Bar
                Container(
                  padding: EdgeInsets.symmetric(horizontal: isDesktop ? 40 : 16, vertical: 20),
                  color: Colors.white,
                  child: Row(
                    children: [
                      if (isDesktop) ...[
                        const Text('Pending Verifications', style: TextStyle(color: Colors.grey, fontSize: 16, fontWeight: FontWeight.bold)),
                        const SizedBox(width: 24),
                      ],
                      Expanded(
                        child: Container(
                          height: 40,
                          decoration: BoxDecoration(
                            color: const Color(0xFFF4F6F8),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: TextField(
                            controller: _searchController,
                            onChanged: (value) {
                              setState(() {
                                _searchQuery = value.toLowerCase();
                              });
                            },
                            decoration: InputDecoration(
                              hintText: 'Search...',
                              prefixIcon: const Icon(Icons.search, color: Colors.grey),
                              suffixIcon: _searchQuery.isNotEmpty
                                  ? IconButton(
                                      icon: const Icon(Icons.clear, color: Colors.grey, size: 20),
                                      onPressed: () {
                                        _searchController.clear();
                                        setState(() {
                                          _searchQuery = "";
                                        });
                                      },
                                    )
                                  : null,
                              border: InputBorder.none,
                              contentPadding: const EdgeInsets.symmetric(vertical: 10),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 20),
                      const Icon(Icons.notifications_none, color: Colors.grey),
                    ],
                  ),
                ),

                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(40.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Pending Verifications',
                          style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF2C3E50)),
                        ),
                        const SizedBox(height: 30),
                        
                        Expanded(
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: LayoutBuilder(
                              builder: (context, constraints) {
                                return SingleChildScrollView(
                                  scrollDirection: Axis.horizontal,
                                  child: SizedBox(
                                    width: constraints.maxWidth > 900 ? constraints.maxWidth : 900,
                                    child: Column(
                                      children: [
                                        Padding(
                                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                                          child: Row(
                                            children: [
                                              Expanded(flex: 3, child: Text('DRIVER PROFILE', style: _headerStyle())),
                                              Expanded(flex: 2, child: Text('SUBMITTED', style: _headerStyle())),
                                              Expanded(flex: 2, child: Text('DOCUMENTS', style: _headerStyle())),
                                              Expanded(flex: 2, child: Text('STATUS', style: _headerStyle())),
                                              Expanded(flex: 2, child: Text('ACTIONS', style: _headerStyle(), textAlign: TextAlign.right)),
                                            ],
                                          ),
                                        ),
                                        const Divider(height: 1),
                                        
                                        Expanded(
                                            child: StreamBuilder<QuerySnapshot>(
                                              stream: FirebaseFirestore.instance.collection('drivers').where('approved', isEqualTo: false).snapshots(),
                                            builder: (context, snapshot) {
                                              if (snapshot.hasError) {
                                                return Center(child: Text('Error: ${snapshot.error}'));
                                              }
                                              if (!snapshot.hasData) {
                                                return const Center(child: CircularProgressIndicator());
                                              }
                                              final docsList = snapshot.data!.docs.where((doc) {
                                                  final data = doc.data() as Map<String, dynamic>? ?? {};
                                                  final status = data['status'] ?? '';
                                                  final verificationStatus = data['verification']?['status'] ?? '';
                                                  
                                                  if (status == 'rejected' || verificationStatus == 'rejected') {
                                                    return false;
                                                  }
                                                  
                                                  if (_searchQuery.isNotEmpty) {
                                                    final firstName = (data['firstName'] ?? '').toString().toLowerCase().trim();
                                                    final lastName = (data['lastName'] ?? '').toString().toLowerCase().trim();
                                                    final fullName = '$firstName $lastName';
                                                    final phone = (data['phone'] ?? '').toString().toLowerCase().trim();
                                                    final query = _searchQuery.trim();
                                                    
                                                    if (!fullName.contains(query) && !phone.contains(query)) {
                                                      return false;
                                                    }
                                                  }
                                                  return true;
                                              }).toList();

                                              final int itemsLimit = 7;
                                              int totalPages = (docsList.isEmpty) ? 1 : (docsList.length / itemsLimit).ceil();
                                              if (_currentPage > totalPages) _currentPage = totalPages;
                                              if (_currentPage < 1) _currentPage = 1;
                                              
                                              final startIndex = (_currentPage - 1) * itemsLimit;
                                              final endIndex = (startIndex + itemsLimit > docsList.length) ? docsList.length : startIndex + itemsLimit;
                                              final paginatedDocs = startIndex < docsList.length ? docsList.sublist(startIndex, endIndex) : [];
                                              
                                              return Column(
                                                children: [
                                                  Expanded(
                                                    child: ListView.separated(
                                                      itemCount: paginatedDocs.length,
                                                      separatorBuilder: (context, index) => const Divider(height: 1),
                                                      itemBuilder: (context, index) {
                                                        final doc = paginatedDocs[index];
                                                        final data = doc.data() as Map<String, dynamic>? ?? {};
                                                        final firstName = data['firstName'] ?? '';
                                                        final lastName = data['lastName'] ?? '';
                                                        final name = '$firstName $lastName'.trim().isEmpty ? 'Unknown' : '$firstName $lastName'.trim();
                                                        final phone = data['phone'] ?? '';
                                                        
                                                        String date = '';
                                                        if (data['createdAt'] is Timestamp) {
                                                          DateTime dt = (data['createdAt'] as Timestamp).toDate();
                                                          date = '${dt.month}/${dt.day}/${dt.year}';
                                                        }
                                                        final image = 'assets/avatar1.png';
                                                        
                                                        return _buildDataRow(context, doc.id, name, phone, date, image);
                                                      },
                                                    ),
                                                  ),
                                                  Padding(
                                                    padding: const EdgeInsets.all(24.0),
                                                    child: Row(
                                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                      children: [
                                                        Text('SHOWING ${docsList.length} PENDING APPLICANT${docsList.length == 1 ? '' : 'S'}', style: const TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.bold)),
                                                        Row(
                                                          children: [
                                                            InkWell(
                                                              onTap: _currentPage > 1 ? () => setState(() => _currentPage--) : null,
                                                              child: Icon(Icons.chevron_left, color: _currentPage > 1 ? const Color(0xFF2952FF) : Colors.grey),
                                                            ),
                                                            const SizedBox(width: 16),
                                                            ...List.generate(totalPages, (index) {
                                                              int pageNum = index + 1;
                                                              bool isSelected = pageNum == _currentPage;
                                                              return InkWell(
                                                                onTap: () => setState(() => _currentPage = pageNum),
                                                                child: Container(
                                                                  margin: const EdgeInsets.only(right: 16),
                                                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                                                  decoration: BoxDecoration(
                                                                    color: isSelected ? const Color(0xFF2952FF) : Colors.transparent, 
                                                                    borderRadius: BorderRadius.circular(4)
                                                                  ),
                                                                  child: Text(pageNum.toString(), style: TextStyle(color: isSelected ? Colors.white : Colors.grey, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
                                                                ),
                                                              );
                                                            }),
                                                            InkWell(
                                                              onTap: _currentPage < totalPages ? () => setState(() => _currentPage++) : null,
                                                              child: Icon(Icons.chevron_right, color: _currentPage < totalPages ? const Color(0xFF2952FF) : Colors.grey),
                                                            ),
                                                          ],
                                                        )
                                                      ],
                                                    ),
                                                  ),
                                                ],
                                              );
                                            },
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  TextStyle _headerStyle() => const TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.2);

  Future<Map<String, dynamic>?> _getDocumentMetadata(String docId, String folderName) async {
    final String path = 'users/$docId/verification/$folderName';
    debugPrint('STORAGE_DEBUG: Attempting to list path -> $path');
    
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      debugPrint('STORAGE_DEBUG ERROR: No authenticated user found.');
      return {'error': 'Not Authenticated. Please login again.'};
    }
    
    try {
      final Reference folderRef = FirebaseStorage.instance
          .ref('users')
          .child(docId)
          .child('verification')
          .child(folderName);

      final ListResult result = await folderRef.listAll();
      debugPrint('STORAGE_DEBUG: Result for $folderName -> Items: ${result.items.length}, Prefixes: ${result.prefixes.length}');
      
      if (result.items.isNotEmpty) {
        final Reference ref = result.items.last; // Typically last uploaded is best
        final String downloadUrl = await ref.getDownloadURL();
        final FullMetadata metadata = await ref.getMetadata();
        
        debugPrint('STORAGE_DEBUG: Successfully fetched -> ${ref.name}');
        
        return {
          'url': downloadUrl,
          'name': ref.name,
          'timeCreated': metadata.timeCreated,
        };
      } else {
        debugPrint('STORAGE_DEBUG: No items found in $path');
      }
    } catch (e) {
      debugPrint('STORAGE_DEBUG ERROR: $e');
      String errorMessage = e.toString();
      if (errorMessage.contains('permission-denied')) {
        errorMessage = 'Permission Denied. Check your Firebase Storage Rules.';
      } else if (errorMessage.contains('object-not-found')) {
        errorMessage = 'Folder/File not found in Storage.';
      }
      return {'error': errorMessage};
    }
    return null;
  }

  Widget _buildDynamicDocumentItem(String docId, String folderName, String titleStr, IconData iconData) {
    return FutureBuilder<Map<String, dynamic>?>(
      future: _getDocumentMetadata(docId, folderName),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
           return Container(
             padding: const EdgeInsets.all(16),
             margin: const EdgeInsets.only(bottom: 8),
             decoration: BoxDecoration(color: Colors.white, border: Border.all(color: Colors.grey[200]!), borderRadius: BorderRadius.circular(12)),
             child: const Center(child: CircularProgressIndicator()),
           );
        }
        final docMeta = snapshot.data;
        if (docMeta != null && docMeta.containsKey('error')) {
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            margin: const EdgeInsets.only(bottom: 8),
            decoration: BoxDecoration(color: Colors.white, border: Border.all(color: Colors.red[200]!), borderRadius: BorderRadius.circular(12)),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                     Icon(iconData, color: Colors.grey[600], size: 20),
                     const SizedBox(width: 12),
                     Text(folderName, style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 13)),
                  ],
                ),
                Expanded(
                  child: Text(
                    'Error: ${docMeta['error']}',
                    style: const TextStyle(color: Colors.red, fontSize: 10, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.right,
                    overflow: TextOverflow.ellipsis,
                    maxLines: 2,
                  ),
                ),
              ],
            ),
          );
        }

        if (docMeta == null) {
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            margin: const EdgeInsets.only(bottom: 8),
            decoration: BoxDecoration(color: Colors.white, border: Border.all(color: Colors.grey[200]!), borderRadius: BorderRadius.circular(12)),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                     const SizedBox(width: 12),
                     Expanded(
                       child: Column(
                         crossAxisAlignment: CrossAxisAlignment.start,
                         children: [
                           Text(folderName, style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 13)),
                           Text('Storage: users/$docId/verification/$folderName', style: const TextStyle(color: Colors.grey, fontSize: 8)),
                         ],
                       ),
                     ),
                  ],
                ),
                const Text('Missing', style: TextStyle(color: Colors.red, fontSize: 12, fontWeight: FontWeight.bold)),
              ],
            ),
          );
        }

        DateTime? timeCreated = docMeta['timeCreated'];
        String formattedDate = timeCreated != null ? '${timeCreated.month}/${timeCreated.day}/${timeCreated.year}' : 'Unknown Date';
        String fileName = docMeta['name'] ?? 'document';
        String docUrl = docMeta['url'] ?? '';

        return Container(
          padding: const EdgeInsets.all(16),
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: Colors.grey[200]!),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(iconData, color: Colors.grey[600]),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(folderName, style: const TextStyle(fontWeight: FontWeight.bold)),
                          Text('Updated on $formattedDate', style: TextStyle(color: Colors.grey[500], fontSize: 12)),
                        ],
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE0F9ED),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text('Uploaded', style: TextStyle(color: Color(0xFF00C875), fontSize: 10, fontWeight: FontWeight.bold)),
                  )
                ],
              ),
              const SizedBox(height: 16),
              InkWell(
                onTap: () async {
                  final Uri url = Uri.parse(docUrl);
                  if (await canLaunchUrl(url)) {
                    await launchUrl(url);
                  }
                },
                child: Container(
                  height: 180,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: (fileName.toLowerCase().endsWith('.png') || fileName.toLowerCase().endsWith('.jpg') || fileName.toLowerCase().endsWith('.jpeg'))
                        ? Image.network(
                            docUrl, 
                            fit: BoxFit.cover,
                            width: double.infinity,
                            height: double.infinity,
                            errorBuilder: (context, error, stackTrace) {
                              debugPrint('Image load error: $error');
                              return Center(
                                child: Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Text('Error loading image:\n$error\nTry opening in Incognito window', textAlign: TextAlign.center, style: const TextStyle(color: Colors.red, fontSize: 10)),
                                ),
                              );
                            },
                          )
                        : Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.picture_as_pdf, color: Colors.black54, size: 48),
                              const SizedBox(height: 12),
                              Text(titleStr.toUpperCase(), style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold, letterSpacing: 1)),
                            ],
                          ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              InkWell(
                onTap: () async {
                  final Uri url = Uri.parse(docUrl);
                  if (await canLaunchUrl(url)) {
                    await launchUrl(url);
                  }
                },
                child: Row(
                  children: [
                    const Icon(Icons.link, color: Color(0xFF2952FF), size: 16),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        fileName,
                        style: const TextStyle(color: Color(0xFF2952FF), fontSize: 12, fontWeight: FontWeight.w600),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDocumentItem(String title) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.grey[200]!),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(Icons.description_outlined, color: Colors.grey[600], size: 20),
              const SizedBox(width: 12),
              Text(title, style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 13)),
            ],
          ),
          Icon(Icons.check_circle_outline, color: Colors.grey[400], size: 20),
        ],
      ),
    );
  }

  void _approveDriver(BuildContext context, String docId) async {
    try{
      final String currentAdminId = FirebaseAuth.instance.currentUser!.uid;
      await FirebaseFirestore.instance.collection('drivers').doc(docId).update({
        'approved': true,
        'status': 'approved',
        'approvedBy': currentAdminId,
        'approvedAt': FieldValue.serverTimestamp(),
        'verification.status': 'approved',
      });
      if(context.mounted){
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Driver approved successfully')));
      }
    }catch(e){
      if(context.mounted){
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error approving driver: $e')));
      }
    }
  }

  void _rejectDriver(BuildContext context, String docId) async {
    try{
      final String currentAdminId = FirebaseAuth.instance.currentUser!.uid;
      await FirebaseFirestore.instance.collection('drivers').doc(docId).update({
        'approved': false,
        'status': 'rejected',
        'rejectedBy': currentAdminId,
        'rejectedAt': FieldValue.serverTimestamp(),
        'verification.status': 'rejected',
      });
      if(context.mounted){
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Driver rejected successfully')));
      }
    }catch(e){
      if(context.mounted){
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error rejecting driver: $e')));
      }
    }
  }

  void _showDriverDetailsDialog(BuildContext context, String docId, String name, String phone) {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          backgroundColor: Colors.white,
          child: Container(
            width: 550,
            constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.9),
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(context),
                    ),
                    Row(
                      children: [
                        TextButton(
                          onPressed: () {
                            Navigator.pop(context);
                            _rejectDriver(context, docId);
                          },
                          style: TextButton.styleFrom(
                            backgroundColor: Colors.red[50],
                            foregroundColor: Colors.red,
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                          child: const Text('REJECT', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                        ),
                        const SizedBox(width: 12),
                        ElevatedButton(
                          onPressed: () {
                            Navigator.pop(context);
                            _approveDriver(context, docId);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF2952FF),
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            elevation: 0,
                          ),
                          child: const Text('APPROVE APPLICATION', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Profile Section
                        Row(
                          children: [
                            const CircleAvatar(
                              radius: 24,
                              backgroundColor: Colors.grey,
                              child: Icon(Icons.person, color: Colors.white),
                            ),
                            const SizedBox(width: 16),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF2C3E50))),
                                Text('$phone', style: const TextStyle(color: Colors.grey, fontSize: 12)),
                              ],
                            )
                          ],
                        ),
                        const SizedBox(height: 32),
                        const Text('VERIFICATION DOCUMENTS', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 1.2)),
                        const SizedBox(height: 16),
                        _buildDynamicDocumentItem(docId, 'vehicle_insurance', 'Insurance Paperwork', Icons.home_work_outlined),
                        _buildDynamicDocumentItem(docId, 'driver_license', 'Driver License', Icons.badge_outlined),
                        _buildDynamicDocumentItem(docId, 'national_id', 'National ID', Icons.credit_card_outlined),
                        const SizedBox(height: 32),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.grey[50],
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.grey[200]!),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildDataRow(BuildContext context, String docId, String name, String phone, String date, String avatarUrl) {
    return InkWell(
      onTap: () => _showDriverDetailsDialog(context, docId, name, phone),
      child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Row(
        children: [
          // Profile
          Expanded(
            flex: 3,
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: Colors.grey[300],
                  child: const Icon(Icons.person, color: Colors.white), // Replace with actual image: NetworkImage(avatarUrl)
                ),
                const SizedBox(width: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF2C3E50))),
                    const SizedBox(height: 4),
                    Text(phone, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                  ],
                ),
              ],
            ),
          ),
          // Date
          Expanded(
            flex: 2,
            child: Text(date, style: const TextStyle(color: Color(0xFF2C3E50), fontWeight: FontWeight.w500)),
          ),
          // Documents Badge
          Expanded(
            flex: 2,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFE0F9ED),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.check_circle, color: Color(0xFF00C875), size: 16),
                  SizedBox(width: 6),
                  Text('COMPLETED', style: TextStyle(color: Color(0xFF00C875), fontSize: 11, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ),
          // Status Badge
          Expanded(
            flex: 2,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFE8EFFF),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.access_time, color: Color(0xFF5D7DF3), size: 16),
                  SizedBox(width: 6),
                  Text('PENDING', style: TextStyle(color: Color(0xFF5D7DF3), fontSize: 11, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ),
          // Actions
          Expanded(
            flex: 2,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                ElevatedButton(
                  onPressed: () => _approveDriver(context, docId),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2952FF),
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  ),
                  child: const Text('Approve', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                ),
                const SizedBox(width: 16),
                TextButton(
                  onPressed: () => _rejectDriver(context, docId),
                  child: const Text('Reject', style: TextStyle(color: Colors.red, fontWeight: FontWeight.w600)),
                ),
              ],
            ),
          ),
        ],
      ),
      ),
    );
  }
}

class _SidebarItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final bool isActive;
  final BuildContext context;

  const _SidebarItem({required this.icon, required this.title, this.isActive = false, required this.context});

  @override
  Widget build(BuildContext buildContext) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8, right: 16, left: 16),
      decoration: BoxDecoration(
        color: isActive ? const Color(0xFF2952FF) : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
      ),
      child: ListTile(
        leading: Icon(icon, color: isActive ? Colors.white : Colors.grey[600]),
        title: Text(
          title,
          style: TextStyle(
            color: isActive ? Colors.white : Colors.grey[800],
            fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        onTap: () {
          if (title == "Dashboard") {
            Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const DashboardPage()));
          } else if (title == "Driver Bonuses") {
            Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const BonusPage()));
          } else if (title == "Rider Discounts") {
            Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const BonusPageRider()));
          } else if (title == "Pending Verifications") {
          }
          else if (title == "Logout") {
            Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginScreen()));
          }
        },
      ),
    );
  }
}