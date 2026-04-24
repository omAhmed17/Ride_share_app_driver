import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'DashboardPage.dart';
import 'bonus_page_rider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'login_page.dart';
import 'accept_driver.dart';

class BonusPage extends StatefulWidget {
  const BonusPage({Key? key}) : super(key: key);

  @override
  State<BonusPage> createState() => _BonusPageState();
}

class _BonusPageState extends State<BonusPage> {
  double _minimumRating = 4.8;
  String _selectedSchedule = 'Weekly';

  final TextEditingController _targetTripsController = TextEditingController();
  final TextEditingController _bonusAmountController = TextEditingController();

  String _lastUpdatedBy = "Never";
  DateTime? _lastUpdated;

  @override
  void initState() {
    super.initState();
    _fetchSettings();
  }

  @override
  void dispose() {
    _targetTripsController.dispose();
    _bonusAmountController.dispose();
  super.dispose();
}
  Future<void> _fetchSettings() async {
    try {
      var snapshot = await FirebaseFirestore.instance
          .collection('settings')
          .doc('bonus_config')
          .get();

      if (snapshot.exists) {
        final data = snapshot.data();
        setState(() {
          _targetTripsController.text = data?['targetTrips']?.toString() ?? "100";
          _bonusAmountController.text = data?['bonusAmount']?.toString() ?? "250";
          _minimumRating = (data?['ratingThreshold'] ?? 4.8).toDouble().clamp(3.0, 5.0);
          _selectedSchedule = data?['payoutSchedule'] ?? 'Weekly';
          _lastUpdatedBy = data?['lastUpdatedBy'] ?? "System Admin";
          _lastUpdated = (data?['lastUpdated'] as Timestamp?)?.toDate();
        });
      }
    } catch (e) {
      debugPrint("Error fetching settings: $e");
    }
  }

  Future<void> _saveSettings() async {
    try {
      final String currentAdminId = FirebaseAuth.instance.currentUser?.uid ?? "Unknown Admin";
      await FirebaseFirestore.instance.collection('settings').doc('bonus_config').set({
        'targetTrips': int.tryParse(_targetTripsController.text) ?? 100,
        'bonusAmount': double.tryParse(_bonusAmountController.text) ?? 250.0,
        'ratingThreshold': _minimumRating,
        'payoutSchedule': _selectedSchedule,
        'lastUpdated': FieldValue.serverTimestamp(),
        'lastUpdatedBy': currentAdminId,
      });

      _fetchSettings(); // Refresh to show latest update info
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Changes saved successfully!")),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error saving: $e")),
      );
    }
  }
  @override
  Widget build(BuildContext context) {
    bool isDesktop = MediaQuery.of(context).size.width >= 1024;
    return Scaffold(
      appBar: isDesktop
          ? null
          : AppBar(
              title: const Text("Bonus Configuration", style: TextStyle(color: Colors.black)),
              backgroundColor: Colors.white,
              iconTheme: const IconThemeData(color: Colors.black),
              elevation: 0,
            ),
      drawer: isDesktop ? null : const Drawer(child: Sidebar(activeItem: 'Driver Bonuses')),
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Sidebar
          if (isDesktop)
            const Expanded(
              flex: 2,
              child: Sidebar(activeItem: 'Driver Bonuses'),
            ),
          // Main Content
          Expanded(
            flex: 10,
            child: Column(
              children: [
                const Header(title: "Bonus Configuration"),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(32.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Bonus Threshold Configuration",
                          style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF111827)),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          "Configure and manage driver performance bonuses and payout rules.",
                          style: TextStyle(fontSize: 16, color: Colors.grey),
                        ),
                        const SizedBox(height: 32),
                        LayoutBuilder(
                          builder: (context, constraints) {
                            if (constraints.maxWidth < 800) {
                              return Column(
                                children: [
                                  _buildTripMilestoneCard(),
                                  const SizedBox(height: 24),
                                  _buildRatingThresholdsCard(),
                                  const SizedBox(height: 24),
                                  _buildPayoutScheduleCard(),
                                  const SizedBox(height: 24),
                                  _buildActionsCard(),
                                ],
                              );
                            } else {
                              return Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    flex: 7,
                                    child: Column(
                                      children: [
                                        _buildTripMilestoneCard(),
                                        const SizedBox(height: 24),
                                        _buildRatingThresholdsCard(),
                                        const SizedBox(height: 24),
                                        _buildPayoutScheduleCard(),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 24),
                                  Expanded(
                                    flex: 3,
                                    child: _buildActionsCard(),
                                  ),
                                ],
                              );
                            }
                          },
                        )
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

  // ==============================
  // WIDGET: Trip Milestone Card
  // ==============================
  Widget _buildTripMilestoneCard() {
    return _BaseCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.emoji_events_outlined, color: Color(0xFF2563EB)),
              SizedBox(width: 12),
              Text("Trip Milestone Bonuses", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 24),
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth < 400) {
                return Column(
                  children: [
                    _buildCustomTextField(
                      label: "Target Trips",
                      controller: _targetTripsController,
                      subtext: "Number of completed trips required",
                    ),
                    const SizedBox(height: 16),
                    _buildCustomTextField(
                      label: "Bonus Amount (\$)",
                      controller: _bonusAmountController,
                      subtext: "Payout for reaching the target",
                    ),
                  ],
                );
              }
              return Row(
                children: [
                  Expanded(
                    child: _buildCustomTextField(
                      label: "Target Trips",
                      controller: _targetTripsController,
                      subtext: "Number of completed trips required",
                    ),
                  ),
                  const SizedBox(width: 24),
                  Expanded(
                    child: _buildCustomTextField(
                      label: "Bonus Amount (\$)",
                      controller: _bonusAmountController,
                      subtext: "Payout for reaching the target",
                    ),
                  ),
                ],
              );
            },
          )
        ],
      ),
    );
  }

  Widget _buildCustomTextField({required String label, required String subtext, required TextEditingController controller}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
          ],
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.grey[50],
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.grey[200]!),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFF2563EB)),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(subtext, style: TextStyle(color: Colors.grey[500], fontSize: 12)),
      ],
    );
  }

  // ==============================
  // WIDGET: Rating Thresholds Card
  // ==============================
  Widget _buildRatingThresholdsCard() {
    return _BaseCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Icon(Icons.star_border, color: Color(0xFF2563EB)),
                  SizedBox(width: 12),
                  Text("Rating Thresholds", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ],
              ),
              Text(
                "${_minimumRating.toStringAsFixed(1)} / 5.0",
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF2563EB)),
              ),
            ],
          ),
          const SizedBox(height: 24),
          const Text("Minimum Driver Rating", style: TextStyle(fontWeight: FontWeight.w500)),
          const SizedBox(height: 8),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: const Color(0xFFE0E7FF),
              inactiveTrackColor: Colors.grey[200],
              thumbColor: const Color(0xFF2563EB),
              trackHeight: 8.0,
              overlayColor: const Color(0xFF2563EB).withOpacity(0.1),
            ),
            child: Slider(
              value: _minimumRating,
              min: 3.0,
              max: 5.0,
              divisions: 20, // 0.1 steps
              onChanged: (value) {
                setState(() {
                  _minimumRating = value;
                });
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: ['3.0', '3.5', '4.0', '4.5', '5.0']
                  .map((e) => Text(e, style: const TextStyle(color: Colors.grey, fontSize: 12)))
                  .toList(),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            "Drivers must maintain this minimum rating to be eligible for any milestone bonuses.",
            style: TextStyle(color: Colors.grey[600], fontSize: 13),
          )
        ],
      ),
    );
  }

  // ==============================
  // WIDGET: Payout Schedule Card
  // ==============================
  Widget _buildPayoutScheduleCard() {
    return _BaseCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.calendar_today_outlined, color: Color(0xFF2563EB)),
              SizedBox(width: 12),
              Text("Payout Schedule", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 24),
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth < 450) {
                return Column(
                  children: [
                    _buildScheduleOption('Weekly', 'Every Monday'),
                    const SizedBox(height: 16),
                    _buildScheduleOption('Monthly', 'Every month'),
                    const SizedBox(height: 16),
                    _buildScheduleOption('Yearly', 'Every year'),
                  ],
                );
              }
              return Row(
                children: [
                  Expanded(child: _buildScheduleOption('Weekly', 'Every Monday')),
                  const SizedBox(width: 16),
                  Expanded(child: _buildScheduleOption('Monthly', '1st of Month')),
                  const SizedBox(width: 16),
                  Expanded(child: _buildScheduleOption('Yearly', '1st of Year')),
                ],
              );
            },
          )
        ],
      ),
    );
  }

  Widget _buildScheduleOption(String title, String subtitle) {
    bool isSelected = _selectedSchedule == title;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        hoverColor: const Color(0xFF2563EB).withOpacity(0.05),
        onTap: () {
          setState(() {
            _selectedSchedule = title;
          });
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFF2563EB).withOpacity(0.02) : Colors.white,
            border: Border.all(
              color: isSelected ? const Color(0xFF2563EB) : Colors.grey[200]!,
              width: isSelected ? 2 : 1,
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isSelected ? const Color(0xFF2563EB) : Colors.grey[400]!,
                    width: isSelected ? 6 : 1,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: isSelected ? const Color(0xFF2563EB) : Colors.black87)),
                  const SizedBox(height: 4),
                  Text(subtitle, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }

  // ==============================
  // WIDGET: Actions Card
  // ==============================
  Widget _buildActionsCard() {
    return _BaseCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Actions", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton.icon(
              onPressed: () {
                _saveSettings();
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Changes safely saved!")));
              },
              icon: const Icon(Icons.save, color: Colors.white, size: 18),
              label: const Text("Save Changes", style: TextStyle(fontSize: 16, color: Colors.white)),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2563EB),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                elevation: 0,
              ),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: TextButton.icon(
              onPressed: () {
                setState(() {
                  _targetTripsController.text = "100";
                  _bonusAmountController.text = "250";
                  _minimumRating = 4.8;
                  _selectedSchedule = 'Weekly';
                });
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Reset to Default Settings")));
              },
              icon: const Icon(Icons.refresh, color: Colors.black87, size: 18),
              label: const Text("Reset to Default", style: TextStyle(fontSize: 16, color: Colors.black87, fontWeight: FontWeight.w600)),
              style: TextButton.styleFrom(
                backgroundColor: Colors.grey[100],
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
          ),
          const SizedBox(height: 32),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.access_time, size: 14, color: Colors.grey[400]),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _lastUpdated != null 
                    ? "Last updated: ${_lastUpdated!.day}/${_lastUpdated!.month}/${_lastUpdated!.year} by $_lastUpdatedBy"
                    : "Last updated: Never",
                  style: TextStyle(color: Colors.grey[400], fontSize: 12),
                ),
              ),
            ],
          )
        ],
      ),
    );
  }
}

// ==============================
// HELPER: Base Card Container
// ==============================
class _BaseCard extends StatefulWidget {
  final Widget child;
  const _BaseCard({Key? key, required this.child}) : super(key: key);

  @override
  State<_BaseCard> createState() => _BaseCardState();
}

class _BaseCardState extends State<_BaseCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        transform: Matrix4.translationValues(0, _isHovered ? -3 : 0, 0),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(_isHovered ? 0.06 : 0.02), 
              blurRadius: _isHovered ? 20 : 10, 
              offset: Offset(0, _isHovered ? 8 : 4)
            ),
          ],
        ),
        child: widget.child,
      ),
    );
  }
}

// ==============================
// REUSABLE COMPONENTS (Sidebar & Header)
// ==============================
class Sidebar extends StatelessWidget {
  final String activeItem;
  const Sidebar({Key? key, required this.activeItem}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(24.0),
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
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text("Admin System", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      Text("Management Portal", style: TextStyle(color: Colors.grey, fontSize: 12)),
                    ],
                  ),
                )
              ],
            ),
          ),
          _buildMenuItem(context, Icons.dashboard_outlined, "Dashboard", activeItem == 'Dashboard'),
          _buildMenuItem(context, Icons.card_giftcard, "Driver Bonuses", activeItem == 'Driver Bonuses'),
          _buildMenuItem(context, Icons.discount, "Rider Discounts", activeItem == 'Rider Discounts'),
          _buildMenuItem(context, Icons.verified_user, "Pending Verifications", activeItem == 'Pending Verifications'),
          const Spacer(),
          const Divider(),
          _buildMenuItem(context, Icons.logout, "Logout", activeItem == 'Logout'),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildMenuItem(BuildContext context, IconData icon, String title, bool isActive) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: isActive ? const Color(0xFF2563EB) : Colors.transparent, 
        borderRadius: BorderRadius.circular(8),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          hoverColor: const Color(0xFF4F46E5).withOpacity(0.1),
          onTap: () {
            // Close drawer internally if open
            if (Scaffold.maybeOf(context)?.isDrawerOpen ?? false) {
              Navigator.pop(context);
            }
            if (title == "Dashboard") {
              Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const DashboardPage()));
            } else if (title == "Rider Discounts") {
              Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const BonusPageRider()));
            } else if (title == "Driver Bonuses") {
              // already here
            } else if (title == "Pending Verifications") {
              Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const AcceptDriverPage()));
            } else if (title == "Logout") {
              Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginScreen()));
            } else {
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("$title selected")));
            }
          },
          child: ListTile(
            leading: Icon(icon, color: title == "Logout" ? Colors.red : (isActive ? Colors.white : Colors.grey[600])),
            title: Text(
              title,
              style: TextStyle(
                color: title == "Logout" ? Colors.red : (isActive ? Colors.white : Colors.grey[800]),
                fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class Header extends StatelessWidget {
  final String title;
  const Header({Key? key, required this.title}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    bool isMobile = MediaQuery.of(context).size.width < 600;
    return Container(
      height: 70,
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        children: [
          if (!isMobile)
            Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.grey)),
          const Spacer(),
        ],
      ),
    );
  }
}