import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:io';

class PharmacyListScreen extends StatefulWidget {
  const PharmacyListScreen({super.key});

  @override
  State<PharmacyListScreen> createState() => _PharmacyListScreenState();
}

class _PharmacyListScreenState extends State<PharmacyListScreen> {
  final List<String> ilceler = [
    "Büyükorhan",
    "Gemlik",
    "Gürsu",
    "Harmancık",
    "İnegöl",
    "İznik",
    "Karacabey",
    "Keles",
    "Kestel",
    "Mudanya",
    "Mustafakemalpaşa",
    "Nilüfer",
    "Orhaneli",
    "Orhangazi",
    "Osmangazi",
    "Yenişehir",
    "Yıldırım",
  ];

  List<dynamic> tumEczaneler = [];
  List<dynamic> filtrelenenEczaneler = [];
  @override
  void initState() {
    super.initState();
    eczaneleriGetir();
  }

  Future<void> eczaneleriGetir() async {
    final url = Uri.parse("http://10.0.2.2/eczane_api/eczaneler.php");

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      setState(() {
        tumEczaneler =
            data; // data:Apiden az önce gelen veridir. Artık örnek verileri kullanma,apiden gelen gerçek verileri kullan.
        filtrelenenEczaneler = List.from(tumEczaneler);
        /* tumEczaneler listesindeki tüm elemanları al,bunlardan yeni bir liste oluştur ve filtrelenenEczaneler değişkenine ata */

        /* tumEczaneler = orjinal liste(hiç bozulmaz)
             filtrelenenEczaneler= ekranda gösterilen liste (arama yaptıkça değişir) */
      });
    }
  }

  final SearchController _searchController = SearchController();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: AppBar(
        title: const Text(
          'Nöbetçi Eczaneler',
          style: TextStyle(
            color: Colors.white,
            fontFamily: 'Inter',
            fontWeight: FontWeight.w300,
          ),
        ),
        centerTitle: true,
        backgroundColor: const Color.fromRGBO(136, 15, 7, 1),
        actions: [
          Icon(Icons.account_circle_sharp, color: Colors.white, size: 32),
        ],
      ),
      body: Container(
        color: Colors.white,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 20.0,
                vertical: 20.0,
              ),
              child: SearchBar(
                controller: _searchController,
                onChanged: (value) {
                  String arananText = value.trim().toLowerCase();

                  setState(() {
                    if (arananText.isEmpty) {
                      filtrelenenEczaneler = List.from(tumEczaneler);
                    } else {
                      filtrelenenEczaneler = tumEczaneler
                          .where(
                            (eczane) => eczane['District']
                                .toString()
                                .toLowerCase()
                                .contains(arananText),
                          )
                          .toList();
                    }
                  });
                },
                leading: const Icon(Icons.search, color: Colors.grey),
                hintText: 'İlçe ismini yazınız',
                hintStyle: const WidgetStatePropertyAll(
                  TextStyle(color: Colors.grey, fontSize: 15),
                ),
                backgroundColor: const WidgetStatePropertyAll(Colors.white),
                elevation: const WidgetStatePropertyAll(02),
                shape: WidgetStatePropertyAll(
                  RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16.0),
                  ),
                ),
                padding: const WidgetStatePropertyAll(
                  EdgeInsets.symmetric(horizontal: 16.0),
                ),
              ),
            ),

            Expanded(
              child: ListView.builder(
                itemCount: filtrelenenEczaneler.length,
                itemBuilder: (context, index) {
                  final eczane = filtrelenenEczaneler[index];

                  return Card(
                    margin: const EdgeInsets.symmetric(
                      horizontal: 36,
                      vertical: 8,
                    ),
                    elevation: 2,
                    color: const Color.fromARGB(255, 255, 255, 255),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // 1. SATIR: Logo ve Eczane Adı
                          Row(
                            children: [
                              CircleAvatar(
                                backgroundColor: const Color.fromARGB(
                                  255,
                                  250,
                                  237,
                                  237,
                                ),
                                radius: 15,
                                child: const Icon(
                                  Icons.local_pharmacy,
                                  color: Colors.red,
                                  size: 18,
                                ),
                              ),
                              const SizedBox(width: 12),

                              Expanded(
                                child: Text(
                                  eczane["Name"].toString(),
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.black,
                                  ),
                                ),
                              ),

                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.red.shade50,
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: Colors.red.shade200,
                                  ),
                                ),
                                child: Text(
                                  eczane["District"].toString(),
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.red,
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 11),

                          Padding(
                            padding: const EdgeInsets.only(left: 10),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Icon(
                                  Icons.location_on_outlined,
                                  color: Color.fromARGB(255, 175, 4, 4),
                                  size: 13,
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    eczane["Address"].toString(),
                                    maxLines: 5,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey,
                                      height: 1.3,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // İki ana satır arasındaki dikey boşluk
                          const SizedBox(height: 16),

                          // 2. SATIR: Telefon ve Yol Tarifi Kutuları
                          Row(
                            children: [
                              // Sol Taraf: Telefon Kutusu
                              Expanded(
                                child: InkWell(
                                  onTap: () async {
                                    final String telefonNo = eczane["Phone"]
                                        .toString();
                                    final Uri telefonUri = Uri.parse(
                                      "tel:$telefonNo",
                                    );

                                    try {
                                      if (await canLaunchUrl(telefonUri)) {
                                        await launchUrl(telefonUri);
                                      } else {
                                        print(
                                          "Arama ekranı açılamadı,numara geçersiz:$telefonNo",
                                        );
                                      }
                                    } catch (e) {
                                      print("Hata oluştu: $e");
                                    }
                                  },

                                  child: Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: const Color.fromARGB(
                                        255,
                                        247,
                                        254,
                                        240,
                                      ),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Row(
                                      children: [
                                        const Icon(
                                          Icons.phone,
                                          color: Color.fromARGB(
                                            255,
                                            29,
                                            102,
                                            32,
                                          ),
                                          size: 20,
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          eczane["Phone"].toString(),
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w400,
                                            fontSize: 13,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),

                              // İki kutu arasındaki yatay boşluk
                              const SizedBox(width: 10),

                              // Sağ Taraf: Yol Tarifi Kutusu
                              Expanded(
                                child: InkWell(
                                  onTap: () async {
                                    final String koordinat = eczane["HaritaUrl"]
                                        .toString();

                                  
                                      

                                    Uri haritaUri;

                                    if (Platform.isIOS) {
                                      haritaUri = Uri.parse(
                                        "http://maps.apple.com/?q=$koordinat",
                                      );
                                    } else {
                                      haritaUri = Uri.parse(
                                      "geo:0,0?q=$koordinat",
                                        );
                                    }

                                    try {
                                      if (await canLaunchUrl(haritaUri)) {
                                        await launchUrl(
                                          haritaUri,
                                          mode: LaunchMode.externalApplication,
                                        );
                                      }
                                    } catch (e) {
                                      print("Hata oluştu: $e");
                                    }
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: const Color.fromARGB(
                                        255,
                                        231,
                                        242,
                                        250,
                                      ),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: const Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          Icons.navigation_outlined,
                                          color: Color.fromARGB(255, 1, 38, 69),
                                          size: 20,
                                        ),
                                        SizedBox(width: 8),
                                        Text(
                                          "Yol Tarifi",
                                          style: TextStyle(
                                            color: Color.fromARGB(
                                              255,
                                              1,
                                              38,
                                              69,
                                            ),
                                            fontWeight: FontWeight.bold,
                                            fontSize: 13,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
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
            ),
          ],
        ),
      ),

      bottomNavigationBar: BottomAppBar(
        color: const Color.fromARGB(255, 253, 247, 247),
        elevation: 10,
        height: 92,
        shape: const CircularNotchedRectangle(),
        notchMargin: 0,

        child: SafeArea(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    icon: const Icon(
                      Icons.home,
                      color: Color.fromARGB(255, 21, 14, 79),
                    ),
                    onPressed: () {},
                  ),
                  const Text('Anasayfa'),
                ],
              ),

              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    icon: const Icon(
                      Icons.history,
                      color: Color.fromARGB(255, 21, 14, 79),
                    ),
                    onPressed: () {},
                  ),
                  const Text('Ziyaretlerim'),
                ],
              ),

              const SizedBox(width: 40),

              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    icon: const Icon(
                      Icons.science_outlined,
                      color: Color.fromARGB(255, 21, 14, 79),
                    ),
                    onPressed: () {},
                  ),
                  const Text('Tetkiklerim'),
                ],
              ),

              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    icon: const Icon(
                      Icons.medication_outlined,
                      color: Color.fromARGB(255, 21, 14, 79),
                    ),
                    onPressed: () {},
                  ),
                  const Text('Reçetelerim'),
                ],
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {},
        child: Icon(
          Icons.keyboard_double_arrow_left_outlined,
          color: Colors.white,
          size: 50,
        ),
        shape: const CircleBorder(),
        foregroundColor: Colors.white,
        backgroundColor: const Color.fromARGB(255, 19, 26, 79),
      ),

      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
    );
  }
}
