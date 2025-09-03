import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const MyApp());
}

// ---------------------------
// ROTAS
// ---------------------------
class AppRoutes {
  static const home = '/';
  static const details = '/details';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case home:
        return MaterialPageRoute(builder: (_) => const ProductListScreen());
      case details:
        final product = settings.arguments as Product;
        return MaterialPageRoute(
          builder: (_) => ProductDetailScreen(product: product),
        );
      default:
        return MaterialPageRoute(
          builder: (_) =>
              const Scaffold(body: Center(child: Text('Rota não encontrada!'))),
        );
    }
  }
}

// ---------------------------
// MODELO DE PRODUTO
// ---------------------------

class Product {
  final int id;
  final String nome;
  final String imagem;
  final String descricao;
  final double preco;

  Product({
    required this.id,
    required this.nome,
    required this.imagem,
    required this.descricao,
    required this.preco,
  });

  factory Product.fromJson(Map<String, dynamic> json) => Product(
    id: json['id'] as int,
    nome: json['nome'] as String,
    imagem: json['imagem'] as String,
    descricao: json['descricao'] as String,
    preco: (json['preco'] as num).toDouble(),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'nome': nome,
    'imagem': imagem,
    'descricao': descricao,
    'preco': preco,
  };
}

// ---------------------------
// APP PRINCIPAL
// ---------------------------
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Comidas',
      theme: ThemeData(primarySwatch: Colors.blue),
      initialRoute: AppRoutes.home,
      onGenerateRoute: AppRoutes.generateRoute,
      debugShowCheckedModeBanner: false,
    );
  }
}

// ---------------------------
// TELA DE LISTA
// ---------------------------
class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key});

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  List<Product> products = [];
  Product? lastViewed;
  String assetPath;
  _ProductListScreenState({this.assetPath = 'assets/data/products.json'});
  @override
  void initState() {
    super.initState();
    _loadProducts();
    _loadLastViewed();
  }

  Future<void> _loadProducts() async {
    final String response = await rootBundle.loadString(assetPath);
    final List<dynamic> data = json.decode(response);
    setState(() {
      products = data.map((e) => Product.fromJson(e)).toList();
    });
  }

  Future<void> _loadLastViewed() async {
    final prefs = await SharedPreferences.getInstance();
    final productJson = prefs.getString('lastViewed');
    if (productJson != null) {
      setState(() {
        lastViewed = Product.fromJson(json.decode(productJson));
      });
    }
  }

  Future<void> _saveLastViewed(Product product) async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setString('lastViewed', json.encode(product.toJson()));
  }

  void _openDetails(Product product) async {
    await _saveLastViewed(product);
    Navigator.pushNamed(
      context,
      AppRoutes.details,
      arguments: product,
    ).then((_) => _loadLastViewed());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Comidas")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Text(
                  "Último item visto",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 8),
            LastViewedCard(
              product: lastViewed,
              onTap: lastViewed != null
                  ? () => _openDetails(lastViewed!)
                  : null,
            ),
            const SizedBox(height: 20),

            const Row(
              children: [
                SizedBox(width: 8),
                Text(
                  "Em alta",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Column(
              children: products
                  .map(
                    (product) => ProductCard(
                      product: product,
                      onTap: () => _openDetails(product),
                    ),
                  )
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------
// WIDGET: CARD ÚLTIMO PRODUTO
// ---------------------------
class LastViewedCard extends StatelessWidget {
  final Product? product;
  final VoidCallback? onTap;

  const LastViewedCard({super.key, this.product, this.onTap});

  @override
  Widget build(BuildContext context) {
    if (product == null) return const SizedBox.shrink();

    return Card(
      child: ListTile(
        onTap: onTap,
        leading: Image.network(product!.imagem, width: 60, height: 60),
        title: Text(
          product!.nome,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(product!.descricao),
      ),
    );
  }
}

// ---------------------------
// WIDGET: CARD PRODUTO
// ---------------------------
class ProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback? onTap;

  const ProductCard({super.key, required this.product, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        onTap: onTap,
        leading: Image.network(product.imagem, width: 60, height: 60),
        title: Text(
          product.nome,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(product.descricao),
        trailing: Text("R\$ ${product.preco}"),
      ),
    );
  }
}

// ---------------------------
// TELA DE DETALHES
// ---------------------------
class ProductDetailScreen extends StatelessWidget {
  final Product product;

  const ProductDetailScreen({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(product.nome)),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Image.network(product.imagem, width: 150, height: 150),
            ),
            const SizedBox(height: 20),
            Text(
              product.nome,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              product.descricao,
              style: const TextStyle(fontSize: 16, color: Colors.black54),
            ),
            const SizedBox(height: 12),
            Text(
              "Preço: R\$ ${product.preco}",
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}
