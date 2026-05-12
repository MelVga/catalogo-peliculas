import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'detalle_pelicula_screen.dart';

class CatalogoScreen extends StatefulWidget {
  const CatalogoScreen({super.key});

  @override
  State<CatalogoScreen> createState() => _CatalogoScreenState();
}

class _CatalogoScreenState extends State<CatalogoScreen> {
  final CollectionReference peliculasRef =
      FirebaseFirestore.instance.collection('peliculas');

  @override
  void initState() {
    super.initState();
    cargarPeliculasIniciales();
  }

  Future<void> cargarPeliculasIniciales() async {
    final snapshot = await peliculasRef.limit(1).get();

    if (snapshot.docs.isEmpty) {
      final peliculas = [
        {
          'titulo': 'Interstellar',
          'anio': 2014,
          'director': 'Christopher Nolan',
          'genero': 'Ciencia ficción',
          'sinopsis':
              'Un grupo de astronautas viaja a través de un agujero de gusano en busca de un nuevo hogar para la humanidad.',
          'imagen': 'assets/images/interstellar.jpg',
        },
        {
          'titulo': 'Coco',
          'anio': 2017,
          'director': 'Lee Unkrich',
          'genero': 'Animación',
          'sinopsis':
              'Miguel, un niño que sueña con ser músico, viaja accidentalmente al mundo de los muertos y descubre la historia de su familia.',
          'imagen': 'assets/images/coco.jpg',
        },
        {
          'titulo': 'El viaje de Chihiro',
          'anio': 2001,
          'director': 'Hayao Miyazaki',
          'genero': 'Fantasía',
          'sinopsis':
              'Chihiro entra a un mundo mágico lleno de espíritus, donde deberá encontrar la forma de salvar a sus padres.',
          'imagen': 'assets/images/chihiro.jpg',
        },
        {
          'titulo': 'The Batman',
          'anio': 2022,
          'director': 'Matt Reeves',
          'genero': 'Acción',
          'sinopsis':
              'Batman investiga una serie de crímenes en Ciudad Gótica mientras descubre una red de corrupción.',
          'imagen': 'assets/images/batman.jpg',
        },
        {
          'titulo': 'Avatar',
          'anio': 2009,
          'director': 'James Cameron',
          'genero': 'Aventura',
          'sinopsis':
              'Un exmarine participa en una misión en Pandora, donde conoce una civilización alienígena y cambia su forma de ver el mundo.',
          'imagen': 'assets/images/avatar.jpg',
        },
      ];

      for (final pelicula in peliculas) {
        await peliculasRef.add(pelicula);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Catálogo de Películas'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pushNamed(context, '/admin');
            },
            child: const Text(
              'Administración',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: peliculasRef.snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(
              child: Text('Error al cargar películas'),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          final peliculas = snapshot.data!.docs;

          if (peliculas.isEmpty) {
            return const Center(
              child: Text('Cargando películas disponibles...'),
            );
          }

          return GridView.builder(
            padding: const EdgeInsets.all(18),
            itemCount: peliculas.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              childAspectRatio: 0.65,
              crossAxisSpacing: 18,
              mainAxisSpacing: 18,
            ),
            itemBuilder: (context, index) {
              final pelicula = peliculas[index];

              return InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          DetallePeliculaScreen(pelicula: pelicula),
                    ),
                  );
                },
                child: Card(
                  color: const Color(0xFF1B1C34),
                  elevation: 6,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    children: [
                      Expanded(
                        child: Image.asset(
                          pelicula['imagen'].toString(),
                          width: double.infinity,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return const Center(
                              child: Icon(Icons.broken_image, size: 50),
                            );
                          },
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(12),
                        child: Text(
                          pelicula['titulo'],
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}