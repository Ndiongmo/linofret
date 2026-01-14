import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../config/app_config.dart';
import '../layouts/main_layout.dart';

class AddPriseEnChargePage extends StatefulWidget {
  const AddPriseEnChargePage({super.key});

  @override
  State<AddPriseEnChargePage> createState() => _AddPriseEnChargePageState();
}

class _AddPriseEnChargePageState extends State<AddPriseEnChargePage> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController destinataireController = TextEditingController();
  final TextEditingController qteColiController = TextEditingController();
  final TextEditingController descriptifController = TextEditingController();
  final TextEditingController doorEnlevementController =
      TextEditingController();
  final TextEditingController doorLivraisonController = TextEditingController();

  int selectedDestinataireId = 0;
  bool isSubmitting = false;

  String? remiseSelection = "magasin";
  String? remiseLivraison = "magasin";
  final int _currentIndex = 1; // Index pour le menu footer

  @override
  void initState() {
    super.initState();
    doorEnlevementController.text = "Je dépose mes colis en magasin";
    doorLivraisonController.text = "Je récupère mes colis en magasin";
  }

  /// Fetch destinataires
  Future<List<Map<String, dynamic>>> _fetchDestinataires(String pattern) async {
    try {
      if (pattern.trim().length < 2) return [];

      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('jwt_token') ?? prefs.getString('token');

      // Define your additional parameters
      final Map<String, String> queryParameters = {'term': pattern};

      final uri = Uri.parse(
        AppConfig.api('/clients/destinataire.json'),
      ).replace(queryParameters: queryParameters);
      final response = await http.get(
        uri,
        headers: token != null ? {'Authorization': 'Bearer $token'} : {},
      );

      if (response.statusCode != 200) return [];

      final data = json.decode(response.body);
      final list = <Map<String, dynamic>>[];

      final items = data["Response"]?["Destinataires"];
      if (items is List) {
        for (var item in items) {
          final dest = item["destinataire"] ?? {};
          final id = dest["id"];
          final nom = (dest["nom"] ?? "").toString();
          final prenom = (dest["prenom"] ?? "").toString();
          final fullname = "$nom $prenom".trim();

          if (fullname.toLowerCase().contains(pattern.toLowerCase())) {
            list.add({"id": id, "name": fullname});
          }
        }
      }
      return list;
    } catch (e) {
      debugPrint("Erreur fetch destinataires: $e");
      return [];
    }
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => isSubmitting = true);

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('jwt_token') ?? prefs.getString('token');

      final uri = Uri.parse(AppConfig.api('/bon2commandes/add.json'));

      final body = {
        "destinataireId": selectedDestinataireId.toString(),
        if (selectedDestinataireId == 0)
          "destinataireName": destinataireController.text.trim(),
        "qte": qteColiController.text.trim(),
        "enlevementId": "3",
        "doorEnlevement": doorEnlevementController.text.trim(),
        "livraisonId": "4",
        "doorLivraison": doorLivraisonController.text.trim(),
      };

      final response = await http.post(
        uri,
        headers: {
          "Content-Type": "application/json",
          if (token != null) "Authorization": "Bearer $token",
        },
        body: json.encode(body),
      );

      final respData = json.decode(response.body);

      if (response.statusCode == 200 &&
          respData["Response"]["Status"] == "Success") {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("✅ Prise en charge enregistrée")),
        );
        Navigator.pop(context, true);
      } else {
        final msg =
            respData["errorMessage"] ?? respData["error"] ?? response.body;
        if (!mounted) return;
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Erreur: $msg")));
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Erreur réseau : $e")));
    }

    setState(() => isSubmitting = false);
  }

  @override
  void dispose() {
    destinataireController.dispose();
    qteColiController.dispose();
    doorEnlevementController.dispose();
    doorLivraisonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MainLayout(
      title: "",
      currentIndex: _currentIndex,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Text(
                'Faites votre demande de prise en charge !',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: Theme.of(context).primaryColor,
                ),
              ),
              const SizedBox(height: 16),

              /// ---- TypeAheadField version ----
              TypeAheadField<Map<String, dynamic>>(
                controller: destinataireController,
                suggestionsCallback: (pattern) async {
                  return await _fetchDestinataires(pattern);
                },
                builder: (context, destinataireController, focusNode) {
                  return TextFormField(
                    controller: destinataireController,
                    focusNode: focusNode,
                    decoration: const InputDecoration(
                      labelText: "Destinataire",
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.person),
                    ),
                    validator: (value) => (value == null || value.isEmpty)
                        ? "Veuillez renseigner le destinataire"
                        : null,
                  );
                },
                itemBuilder: (context, suggestion) {
                  return ListTile(
                    leading: const Icon(Icons.person),
                    title: Text(suggestion["name"] ?? ""),
                  );
                },
                onSelected: (suggestion) {
                  destinataireController.text = suggestion["name"];
                  selectedDestinataireId =
                      int.tryParse(suggestion["id"].toString()) ?? 0;
                },
                emptyBuilder: (context) {
                  return ListTile(
                    title: const Text("Aucun résultat."),
                    subtitle: (destinataireController.text.length > 5)
                        ? const Text("créer un destinataire !")
                        : null,
                    trailing: (destinataireController.text.length > 5)
                        ? const Icon(Icons.add)
                        : null,
                    onTap: () async {
                      final id = await _createNewDestinataire(
                        destinataireController.text,
                      );

                      // Guard against using BuildContext after an async gap
                      if (!mounted) return;

                      if (id != null) {
                        setState(() {
                          selectedDestinataireId = id;
                          // 🎯 Update the text field immediately
                          destinataireController.text =
                              destinataireController.text;
                        });

                        Navigator.pop(context); // close the typeahead popup
                      }
                    },
                  );
                },
              ),

              const SizedBox(height: 16),

              TextFormField(
                controller: qteColiController,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly, // Allows only digits
                ],
                decoration: const InputDecoration(
                  labelText: "Nbre de colis",
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.inventory),
                ),
                validator: (v) =>
                    (v == null || v.isEmpty) ? "Nombre de colis requis" : null,
              ),
              const SizedBox(height: 16),
              // -------------------------------
              // SECTION : Enlèvement des colis
              // -------------------------------
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  //const SizedBox(height: 20),
                  const Text(
                    "Où souhaitez-vous faire enlèver vos colis 🚚 ?",
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),

                  // -----------------------------
                  // DROP-DOWN SELECTION
                  // -----------------------------
                  DropdownButtonFormField<String>(
                    initialValue: remiseSelection,
                    decoration: InputDecoration(
                      labelText: "Lieu d'enlèvement",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: "magasin",
                        child: Text("Dépôt en Magasin"),
                      ),
                      DropdownMenuItem(
                        value: "collecte",
                        child: Text("Demande de Collecte"),
                      ),
                    ],
                    onChanged: (value) {
                      setState(() {
                        remiseSelection = value;

                        if (value == "magasin") {
                          doorEnlevementController.text =
                              "Je dépose mon paquet en magasin";
                        } else {
                          doorEnlevementController.text = "";
                        }
                      });
                    },
                  ),

                  const SizedBox(height: 16),

                  // -----------------------------
                  // CHAMP DOOR ENLEVEMENT
                  // -----------------------------
                  TextFormField(
                    controller: doorEnlevementController,
                    readOnly: remiseSelection == "magasin",
                    decoration: InputDecoration(
                      labelText: remiseSelection == "magasin"
                          ? "Lieu d’enlèvement"
                          : "Adresse d’enlèvement",
                      hintText: remiseSelection == "magasin"
                          ? "Dépôt en magasin"
                          : "Renseignez le lieu d’enlèvement de vos colis",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                      prefixIcon: Icon(Icons.location_on),
                    ),
                    maxLines: 2,
                  ),
                ],
              ),
              const SizedBox(height: 16),

              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  //const SizedBox(height: 30),
                  const Text(
                    "Où souhaitez-vous faire livrer vos colis 📦 ?",
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),

                  DropdownButtonFormField<String>(
                    initialValue: remiseLivraison,
                    decoration: InputDecoration(
                      labelText: "Mode de livraison",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: "magasin",
                        child: Text("Retrait en Magasin"),
                      ),
                      DropdownMenuItem(
                        value: "domicile",
                        child: Text("Livraison à Domicile"),
                      ),
                    ],
                    onChanged: (value) {
                      setState(() {
                        remiseLivraison = value;
                        if (value == "magasin") {
                          doorLivraisonController.text =
                              "Je récupère mon colis en magasin";
                        } else {
                          doorLivraisonController.text = "";
                        }
                      });
                    },
                  ),

                  const SizedBox(height: 16),

                  TextField(
                    controller: doorLivraisonController,
                    readOnly: remiseLivraison == "magasin",
                    decoration: InputDecoration(
                      labelText: "Adresse de livraison",
                      hintText: remiseLivraison == "magasin"
                          ? "Retrait en magasin"
                          : "Renseignez l’adresse de livraison",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                      prefixIcon: Icon(Icons.local_shipping),
                    ),
                    maxLines: 2,
                  ),
                ],
              ),

              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  icon: isSubmitting
                      ? const CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        )
                      : const Icon(Icons.save),
                  label: Text(
                    isSubmitting ? "Enregistrement..." : "Enregistrer",
                  ),
                  onPressed: isSubmitting ? null : _submitForm,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue.shade700,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 30,
                      vertical: 14,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  //Add the create destinataire modal here if needed
  Future<int?> _createNewDestinataire(String fullname) async {
    final parts = fullname.trim().split(" ");
    String nom = parts.isNotEmpty ? parts.first : "";
    String prenom = parts.length > 1 ? parts.sublist(1).join(" ") : "";

    final nomController = TextEditingController(text: nom);
    final prenomController = TextEditingController(text: prenom);
    final adresseController = TextEditingController();
    final telController = TextEditingController();
    final mobileController = TextEditingController();
    final paysController = TextEditingController();
    final villeController = TextEditingController();

    final formKey = GlobalKey<FormState>();

    bool isLoading = false;

    final newId = await showDialog<int>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return AlertDialog(
              title: const Text("Renseignez le destinataire"),
              content: Form(
                key: formKey,
                child: SizedBox(
                  width: 400,
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        TextFormField(
                          controller: nomController,
                          decoration: const InputDecoration(labelText: "Nom"),
                          validator: (v) => v!.isEmpty ? "Obligatoire" : null,
                        ),
                        TextFormField(
                          controller: prenomController,
                          decoration: const InputDecoration(
                            labelText: "Prénom",
                          ),
                        ),
                        TextFormField(
                          controller: adresseController,
                          decoration: const InputDecoration(
                            labelText: "Adresse",
                          ),
                        ),
                        TextFormField(
                          controller: telController,
                          decoration: const InputDecoration(
                            labelText: "Téléphone",
                          ),
                        ),
                        TextFormField(
                          controller: mobileController,
                          decoration: const InputDecoration(
                            labelText: "Mobile",
                          ),
                        ),
                        TextFormField(
                          controller: paysController,
                          decoration: const InputDecoration(labelText: "Pays"),
                        ),
                        TextFormField(
                          controller: villeController,
                          decoration: const InputDecoration(labelText: "Ville"),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              actions: [
                TextButton(
                  child: const Text("Annuler"),
                  onPressed: () => Navigator.pop(context),
                ),
                ElevatedButton(
                  onPressed: isLoading
                      ? null
                      : () async {
                          if (!formKey.currentState!.validate()) return;
                          setModalState(() => isLoading = true);
                          final prefs = await SharedPreferences.getInstance();
                          final token = prefs.getString('jwt_token');
                          final response = await http.post(
                            Uri.parse(
                              AppConfig.api("/clients/destinataire.json"),
                            ),
                            headers: {"Authorization": "Bearer $token"},
                            body: {
                              "nom": nomController.text,
                              "prenom": prenomController.text,
                              "adresse1": adresseController.text,
                              "tel": telController.text,
                              "mobile": mobileController.text,
                              "email":
                                  "${DateTime.now().millisecondsSinceEpoch}@linofret.be",
                              "password": DateTime.now()
                                  .toString(), // auto default
                              "pays": paysController.text,
                              "ville": villeController.text,
                            },
                          );

                          // Guard against using BuildContext after an async gap
                          if (!mounted) return;

                          if (response.statusCode == 200) {
                            final data = jsonDecode(response.body);
                            final id = data["Response"]["Destinataire"]["id"];
                            Navigator.pop(context, id);
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text("Erreur : ${response.body}"),
                              ),
                            );
                          }
                          setModalState(() => isLoading = false);
                        },
                  child: isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text("Créer"),
                ),
              ],
            );
          },
        );
      },
    );

    return newId;
  }
}
