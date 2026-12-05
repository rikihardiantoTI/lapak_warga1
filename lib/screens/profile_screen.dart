import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../data/profile_repository.dart';
import '../domain/models/resident_profile.dart';
import 'profile_settings_screens.dart';

const _profileInk = Color(0xFF07142B);
const _profilePrimary = Color(0xFF005FA3);
const _profileSecondary = Color(0xFF3B9AE8);
const _profileSurface = Color(0xFFEDF5FC);
const _profileOutline = Color(0xFFB2CEE8);
const _profileMuted = Color(0xFF2C4263);

class ProfileScreen extends StatefulWidget {
  final VoidCallback onCreateListing;
  final VoidCallback onOpenMyListings;
  final VoidCallback onOpenFavorites;
  final VoidCallback onOpenNotifications;
  final VoidCallback onOpenOrderHistory;
  final VoidCallback onOpenHelp;
  final VoidCallback onOpenGuidelines;
  final VoidCallback onOpenAbout;
  final Future<bool> Function(bool) onAvailabilityChanged;
  final ProfileRepository profileRepository;
  final int listingCount;
  final int openListingCount;

  const ProfileScreen({
    super.key,
    required this.onCreateListing,
    required this.onOpenMyListings,
    required this.onOpenFavorites,
    required this.onOpenNotifications,
    required this.onOpenOrderHistory,
    required this.onOpenHelp,
    required this.onOpenGuidelines,
    required this.onOpenAbout,
    required this.onAvailabilityChanged,
    required this.profileRepository,
    required this.listingCount,
    required this.openListingCount,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late bool _acceptingOrders;
  bool _isUpdatingAvailability = false;
  bool _isLoadingProfile = true;
  ResidentProfile _profile = const ResidentProfile();

  @override
  void initState() {
    super.initState();
    _acceptingOrders = _allListingsAreOpen;
    _loadProfile();
  }

  @override
  void didUpdateWidget(covariant ProfileScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.listingCount != widget.listingCount ||
        oldWidget.openListingCount != widget.openListingCount) {
      _acceptingOrders = _allListingsAreOpen;
    }
  }

  bool get _allListingsAreOpen =>
      widget.listingCount > 0 && widget.openListingCount == widget.listingCount;

  Future<void> _loadProfile() async {
    try {
      final profile = await widget.profileRepository.loadProfile();
      if (mounted) {
        setState(() {
          _profile = profile;
          _isLoadingProfile = false;
        });
      }
    } catch (error) {
      if (mounted) {
        setState(() => _isLoadingProfile = false);
        _showMessage('Profil gagal dimuat: $error');
      }
    }
  }

  Future<void> _openProfileEditor({bool addressOnly = false}) async {
    final updated = await Navigator.of(context).push<ResidentProfile>(
      MaterialPageRoute(
        builder: (_) => ProfileEditScreen(
          profile: _profile,
          repository: widget.profileRepository,
          addressOnly: addressOnly,
        ),
      ),
    );
    if (updated != null && mounted) setState(() => _profile = updated);
  }

  Future<void> _openNotificationSettings() => Navigator.of(context).push<void>(
    MaterialPageRoute(
      builder: (_) =>
          NotificationSettingsScreen(repository: widget.profileRepository),
    ),
  );

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [_profileSurface, Color(0xFFDFEEFA), Color(0xFFCFE5F7)],
          stops: [0, 0.55, 1],
        ),
      ),
      child: ListView(
        key: const Key('profile-list'),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
        children: [
          _ProfileHeader(
            onOpenFavorites: widget.onOpenFavorites,
            onOpenNotifications: widget.onOpenNotifications,
          ),
          const SizedBox(height: 18),
          _IdentityCard(
            name: _profile.name,
            listingCount: widget.listingCount,
            openListingCount: widget.openListingCount,
            onEdit: _isLoadingProfile ? null : () => _openProfileEditor(),
          ),
          const SizedBox(height: 14),
          _AvailabilityCard(
            listingCount: widget.listingCount,
            openListingCount: widget.openListingCount,
            isAcceptingOrders: _acceptingOrders,
            isUpdating: _isUpdatingAvailability,
            onChanged: _updateAvailability,
          ),
          const SizedBox(height: 20),
          const _ProfileSectionHeading(title: 'Kelola lapak & aktivitas'),
          const SizedBox(height: 8),
          _MenuGroup(
            children: [
              _ProfileMenuItem(
                icon: Icons.add_business_rounded,
                title: 'Buka lapak baru',
                subtitle: 'Tawarkan produk atau jasa ke sekitar Anda',
                onTap: widget.onCreateListing,
              ),
              _ProfileMenuItem(
                icon: Icons.inventory_2_rounded,
                title: 'Lapak saya',
                subtitle: 'Atur status, informasi, kontak, dan harga lapak',
                badge: widget.listingCount,
                onTap: widget.onOpenMyListings,
              ),
              _ProfileMenuItem(
                icon: Icons.favorite_rounded,
                title: 'Lapak tersimpan',
                subtitle: 'Daftar lapak yang Anda tandai',
                onTap: widget.onOpenFavorites,
              ),
              _ProfileMenuItem(
                icon: Icons.receipt_long_rounded,
                title: 'Riwayat pesanan',
                subtitle: 'Lihat permintaan pesanan yang tersimpan',
                isLast: true,
                onTap: widget.onOpenOrderHistory,
              ),
            ],
          ),
          const SizedBox(height: 20),
          const _ProfileSectionHeading(title: 'Pengaturan & informasi'),
          const SizedBox(height: 8),
          _MenuGroup(
            children: [
              _ProfileMenuItem(
                icon: Icons.home_rounded,
                title: 'Alamat rumah',
                subtitle: _isLoadingProfile
                    ? 'Memuat alamat...'
                    : _profile.address.isEmpty
                    ? 'Tambahkan alamat rumah'
                    : _profile.address,
                onTap: _isLoadingProfile
                    ? null
                    : () => _openProfileEditor(addressOnly: true),
              ),
              _ProfileMenuItem(
                icon: Icons.notifications_active_rounded,
                title: 'Pengaturan notifikasi',
                subtitle: 'Atur jenis pemberitahuan yang diinginkan',
                onTap: _openNotificationSettings,
              ),
              _ProfileMenuItem(
                icon: Icons.groups_rounded,
                title: 'Panduan komunitas',
                subtitle: 'Ketentuan berinteraksi dan menjaga keamanan',
                onTap: widget.onOpenGuidelines,
              ),
              _ProfileMenuItem(
                icon: Icons.info_rounded,
                title: 'Tentang aplikasi',
                subtitle: 'Tujuan dan batasan prototipe',
                isLast: true,
                onTap: widget.onOpenAbout,
              ),
            ],
          ),
          const SizedBox(height: 14),
          OutlinedButton.icon(
            key: const Key('profile-help-button'),
            onPressed: widget.onOpenHelp,
            icon: const Icon(Icons.help_outline_rounded, size: 19),
            label: const Text('Bantuan & informasi aplikasi'),
            style: OutlinedButton.styleFrom(
              foregroundColor: _profilePrimary,
              backgroundColor: Colors.white,
              side: const BorderSide(color: _profileOutline),
              minimumSize: const Size.fromHeight(48),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(9),
              ),
              textStyle: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _updateAvailability(bool isOpen) async {
    if (_isUpdatingAvailability || widget.listingCount == 0) return;
    setState(() => _isUpdatingAvailability = true);
    final saved = await widget.onAvailabilityChanged(isOpen);
    if (!mounted) return;
    setState(() {
      if (saved) _acceptingOrders = isOpen;
      _isUpdatingAvailability = false;
    });
  }
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({
    required this.onOpenFavorites,
    required this.onOpenNotifications,
  });

  final VoidCallback onOpenFavorites;
  final VoidCallback onOpenNotifications;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [Colors.white, Color(0xFFDFEEFA), Color(0xFFA8D5FA)],
        ),
        border: Border(
          bottom: BorderSide(
            color: _profilePrimary.withValues(alpha: 0.7),
            width: 2,
          ),
        ),
        borderRadius: BorderRadius.circular(13),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1007142B),
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [_profilePrimary, _profileSecondary],
              ),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.storefront_rounded,
              color: Colors.white,
              size: 21,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Lapak Warga',
                  style: GoogleFonts.spaceGrotesk(
                    color: _profileInk,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                const Text(
                  'Profil usaha lokal',
                  style: TextStyle(
                    color: _profileMuted,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          _HeaderAction(
            key: const Key('profile-favorites-action'),
            tooltip: 'Lapak tersimpan',
            icon: Icons.favorite_border_rounded,
            onPressed: onOpenFavorites,
          ),
          const SizedBox(width: 6),
          _HeaderAction(
            key: const Key('profile-notifications-action'),
            tooltip: 'Notifikasi',
            icon: Icons.notifications_none_rounded,
            onPressed: onOpenNotifications,
          ),
        ],
      ),
    );
  }
}

class _HeaderAction extends StatelessWidget {
  const _HeaderAction({
    super.key,
    required this.tooltip,
    required this.icon,
    required this.onPressed,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      icon: Icon(icon, size: 19),
      style: IconButton.styleFrom(
        foregroundColor: _profileInk,
        backgroundColor: Colors.white.withValues(alpha: 0.9),
        side: const BorderSide(color: _profileOutline),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(7)),
        fixedSize: const Size(38, 38),
        padding: EdgeInsets.zero,
      ),
    );
  }
}

class _IdentityCard extends StatelessWidget {
  const _IdentityCard({
    required this.name,
    required this.listingCount,
    required this.openListingCount,
    required this.onEdit,
  });

  final String name;
  final int listingCount;
  final int openListingCount;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    final closedListingCount = listingCount - openListingCount;
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.white, Color(0xFFDFEEFA), Color(0xFFA8D5FA)],
        ),
        border: Border.all(color: _profileInk, width: 1.5),
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1607142B),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 62,
                height: 62,
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: _profileOutline, width: 2),
                  borderRadius: BorderRadius.circular(9),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x1007142B),
                      blurRadius: 5,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.person_rounded,
                  color: _profilePrimary,
                  size: 34,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 3),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.spaceGrotesk(
                          color: _profileInk,
                          fontSize: 19,
                          height: 1.15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 5),
                      const Text(
                        'Pemilik lapak lokal',
                        style: TextStyle(color: _profileMuted, fontSize: 12),
                      ),
                      const SizedBox(height: 7),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: _profileInk,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.storefront_rounded,
                              color: Color(0xFFA8D5FA),
                              size: 13,
                            ),
                            SizedBox(width: 4),
                            Text(
                              'PROFIL DEMO',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 9,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              IconButton(
                key: const Key('edit-profile-button'),
                tooltip: 'Edit profil',
                onPressed: onEdit,
                icon: const Icon(Icons.edit_rounded, size: 18),
                style: IconButton.styleFrom(
                  foregroundColor: _profilePrimary,
                  backgroundColor: Colors.white,
                  side: const BorderSide(color: _profileOutline),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(7),
                  ),
                  fixedSize: const Size(36, 36),
                  padding: EdgeInsets.zero,
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 11),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.9),
              border: Border.all(color: _profileOutline),
              borderRadius: BorderRadius.circular(9),
            ),
            child: Row(
              children: [
                _ProfileStat(
                  value: '$listingCount',
                  label: 'Lapak',
                  color: _profilePrimary,
                ),
                _ProfileStat(
                  value: '$openListingCount',
                  label: 'Buka',
                  color: const Color(0xFF047857),
                  showDivider: true,
                ),
                _ProfileStat(
                  value: '$closedListingCount',
                  label: 'Tutup',
                  color: _profileMuted,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileStat extends StatelessWidget {
  const _ProfileStat({
    required this.value,
    required this.label,
    required this.color,
    this.showDivider = false,
  });

  final String value;
  final String label;
  final Color color;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        decoration: showDivider
            ? const BoxDecoration(
                border: Border.symmetric(
                  vertical: BorderSide(color: _profileOutline),
                ),
              )
            : null,
        child: Column(
          children: [
            Text(
              value,
              style: GoogleFonts.spaceGrotesk(
                color: color,
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(
                color: _profileMuted,
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AvailabilityCard extends StatelessWidget {
  const _AvailabilityCard({
    required this.listingCount,
    required this.openListingCount,
    required this.isAcceptingOrders,
    required this.isUpdating,
    required this.onChanged,
  });

  final int listingCount;
  final int openListingCount;
  final bool isAcceptingOrders;
  final bool isUpdating;
  final ValueChanged<bool> onChanged;

  String get _statusDescription {
    if (listingCount == 0) return 'Buat lapak untuk mulai menerima pesanan';
    if (openListingCount == listingCount) {
      return 'Semua lapak siap menerima pesanan';
    }
    if (openListingCount == 0) return 'Semua lapak sedang tutup';
    return '$openListingCount dari $listingCount lapak sedang buka';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(13, 12, 8, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: _profileOutline),
        borderRadius: BorderRadius.circular(11),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0C07142B),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 39,
            height: 39,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [_profilePrimary, _profileSecondary],
              ),
              borderRadius: BorderRadius.circular(7),
            ),
            child: const Icon(
              Icons.storefront_rounded,
              color: Colors.white,
              size: 20,
            ),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Status lapak',
                  style: GoogleFonts.spaceGrotesk(
                    color: _profileInk,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  isUpdating ? 'Memperbarui status...' : _statusDescription,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: _profileMuted,
                    fontSize: 11,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            key: const Key('profile-availability-switch'),
            value: isAcceptingOrders,
            onChanged: listingCount == 0 || isUpdating ? null : onChanged,
          ),
        ],
      ),
    );
  }
}

class _ProfileSectionHeading extends StatelessWidget {
  const _ProfileSectionHeading({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: Text(
        title.toUpperCase(),
        style: const TextStyle(
          color: _profileMuted,
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.7,
        ),
      ),
    );
  }
}

class _MenuGroup extends StatelessWidget {
  const _MenuGroup({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: _profileOutline),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0C07142B),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(children: children),
    );
  }
}

class _ProfileMenuItem extends StatelessWidget {
  const _ProfileMenuItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.badge,
    this.isLast = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;
  final int? badge;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Material(
          color: Colors.transparent,
          child: ListTile(
            key: ValueKey('profile-menu-$title'),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 2,
            ),
            minLeadingWidth: 38,
            leading: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: _profileSurface,
                borderRadius: BorderRadius.circular(7),
              ),
              child: Icon(icon, size: 19, color: _profilePrimary),
            ),
            title: Text(
              title,
              style: GoogleFonts.spaceGrotesk(
                color: _profileInk,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
            subtitle: Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: _profileMuted, fontSize: 11),
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (badge != null)
                  Container(
                    constraints: const BoxConstraints(minWidth: 22),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: _profilePrimary,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      '$badge',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                const SizedBox(width: 5),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: _profileMuted,
                  size: 20,
                ),
              ],
            ),
            onTap: onTap,
          ),
        ),
        if (!isLast)
          const Divider(
            height: 1,
            indent: 58,
            endIndent: 12,
            color: _profileOutline,
          ),
      ],
    );
  }
}
