import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  final tituloController = TextEditingController();
  final anioController = TextEditingController();
  final directorController = TextEditingController();
  final generoController = TextEditingController();
  final sinopsisController = TextEditingController();
  final imagenController = TextEditingController();

  Future<void> agregarPelicula() async {
    if (tituloController.text.isEmpty ||
        anioController.text.isEmpty ||
        directorController.text.isEmpty ||
        generoController.text.isEmpty ||
        sinopsisController.text.isEmpty ||
        imagenController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Completa todos los campos')),
      );
      return;
    }

    await FirebaseFirestore.instance.collection('peliculas').add({
      'titulo': tituloController.text.trim(),
      'anio': int.tryParse(anioController.text.trim()) ?? 0,
      'director': directorController.text.trim(),
      'genero': generoController.text.trim(),
      'sinopsis': sinopsisController.text.trim(),
      'imagen': imagenController.text.trim(),
    });

    tituloController.clear();
    anioController.clear();
    directorController.clear();
    generoController.clear();
    sinopsisController.clear();
    imagenController.clear();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Película agregada correctamente')),
    );
  }

  Future<void> eliminarPelicula(String id) async {
    await FirebaseFirestore.instance.collection('peliculas').doc(id).delete();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Película eliminada')),
    );
  }

  @override
  void dispose() {
    tituloController.dispose();
    anioController.dispose();
    directorController.dispose();
    generoController.dispose();
    sinopsisController.dispose();
    imagenController.dispose();
    super.dispose();
  }

  Widget campoTexto(String label, TextEditingController controller,
      {int maxLines = 1}) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Administración'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pushNamed(context, '/catalogo');
            },
            child: const Text(
              'Catálogo',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Text(
              'Agregar película',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            campoTexto('Título', tituloController),
            campoTexto('Año', anioController),
            campoTexto('Director', directorController),
            campoTexto('Género', generoController),
            campoTexto('Sinopsis', sinopsisController, maxLines: 3),
            campoTexto('URL de imagen', imagenController),

            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: agregarPelicula,
              child: const Text('Agregar película'),
            ),

            const Divider(height: 40),

            const Text(
              'Películas registradas',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            StreamBuilder<QuerySnapshot>(
              stream:
                  FirebaseFirestore.instance.collection('peliculas').snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const Text('Error al cargar películas');
                }

                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const CircularProgressIndicator();
                }

                final peliculas = snapshot.data!.docs;

                return ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: peliculas.length,
                  itemBuilder: (context, index) {
                    final pelicula = peliculas[index];

                    return ListTile(
                      leading: Image.asset(
                        pelicula['imagen'].toString(),
                        width: 50,
                        height: 50,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return const Icon(Icons.movie);
                        },
                      ),
                      title: Text(pelicula['titulo']),
                      subtitle: Text('${pelicula['anio']}'),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () {
                          eliminarPelicula(pelicula.id);
                        },
                      ),
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}