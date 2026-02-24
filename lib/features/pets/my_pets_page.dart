import 'package:flutter/material.dart';

import '../../data/api/api_service.dart';
import '../../data/models/pet_profile.dart';
import '../../shared/style/colors.dart';
import '../../shared/widgets/bioscan_app_bar.dart';
import 'pet_form_page.dart';

class MyPetsPage extends StatefulWidget {
  final dynamic userId;
  final String? userName;

  const MyPetsPage({
    super.key,
    required this.userId,
    this.userName,
  });

  @override
  State<MyPetsPage> createState() => _MyPetsPageState();
}

class _MyPetsPageState extends State<MyPetsPage> {
  final ApiService _api = ApiService();

  bool _loading = false;
  List<PetProfile> _pets = [];

  @override
  void initState() {
    super.initState();
    _loadPets();
  }

  Future<void> _loadPets() async {
    setState(() => _loading = true);

    Map<String, dynamic> result;
    try {
      result = await _api.getMyPets(userId: widget.userId);
    } catch (_) {
      result = {'status': 'error', 'message': 'Error de red'};
    }

    if (!mounted) return;

    final status = (result['status'] ?? '').toString();
    if (status == 'success') {
      final data = result['data'];
      if (data is List) {
        final parsed = <PetProfile>[];
        for (final item in data) {
          if (item is Map<String, dynamic>) {
            parsed.add(PetProfile.fromJson(item));
          } else if (item is Map) {
            parsed.add(PetProfile.fromJson(item.cast<String, dynamic>()));
          }
        }
        setState(() => _pets = parsed);
      }
    } else {
      _snack((result['message'] ?? 'Error') as String, kError);
    }

    setState(() => _loading = false);
  }

  void _snack(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: color),
    );
  }

  Future<void> _openCreate() async {
    final ok = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => PetFormPage(
          userId: widget.userId,
          mode: PetFormMode.create,
        ),
      ),
    );

    if (ok == true) _loadPets();
  }

  Future<void> _openEdit(PetProfile pet) async {
    final ok = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => PetFormPage(
          userId: widget.userId,
          mode: PetFormMode.edit,
          pet: pet,
        ),
      ),
    );

    if (ok == true) _loadPets();
  }

  @override
  Widget build(BuildContext context) {
    final displayName = (widget.userName ?? '').trim().isEmpty ? 'Usuario' : widget.userName!.trim();

    return Scaffold(
      appBar: const BioScanAppBar(
        title: 'Mis Mascotas',
        showBackButton: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _Header(displayName: displayName, userId: widget.userId),
            const SizedBox(height: 12),
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : _pets.isEmpty
                      ? Center(
                          child: Text(
                            'No hay mascotas todavía.',
                            style: TextStyle(color: Colors.white.withOpacity(0.7)),
                          ),
                        )
                      : ListView.builder(
                          itemCount: _pets.length,
                          itemBuilder: (ctx, i) => _PetCard(
                            pet: _pets[i],
                            onEdit: () => _openEdit(_pets[i]),
                          ),
                        ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openCreate,
        backgroundColor: kGold,
        foregroundColor: Colors.black,
        icon: const Icon(Icons.add),
        label: const Text('Añadir'),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final String displayName;
  final dynamic userId;

  const _Header({
    required this.displayName,
    required this.userId,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: kSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 22,
            backgroundColor: kGold,
            child: Icon(Icons.pets, color: Colors.black),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Mascotas • $displayName',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Usuario ID: $userId',
                  style: TextStyle(color: Colors.white.withOpacity(0.65), fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PetCard extends StatelessWidget {
  final PetProfile pet;
  final VoidCallback onEdit;

  const _PetCard({
    required this.pet,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final info = <String>[
      if (pet.species.trim().isNotEmpty) pet.species,
      if (pet.breed.trim().isNotEmpty) pet.breed,
      if (pet.age > 0) '${pet.age} años',
      if (pet.weight > 0) '${pet.weight.toStringAsFixed(1)} kg',
    ].join(' • ');

    return Card(
      color: kSurface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: const CircleAvatar(
          backgroundColor: kGold,
          child: Icon(Icons.pets, color: Colors.black),
        ),
        title: Text(
          pet.name,
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          info.isEmpty ? '—' : info,
          style: TextStyle(color: Colors.white.withOpacity(0.7)),
        ),
        trailing: IconButton(
          icon: const Icon(Icons.edit, color: kGold),
          onPressed: onEdit,
        ),
      ),
    );
  }
}