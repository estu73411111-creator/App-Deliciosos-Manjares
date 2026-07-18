import '../models/models.dart';

// Para agregar videos de postres:
// 1. Descarga videos MP4 de postres y guárdalos en assets/videos/
// 2. Cambia las URLs de abajo por rutas de assets, por ejemplo:
//    - 'assets/videos/cheesecake.mp4' (en lugar de URL http)
// 3. Los videos deben ser cortos (15-30 segundos) y en formato MP4

final List<Recipe> sampleRecipes = [
  Recipe(
    id: 'r1',
    title: 'Alfajores Caseros',
    description: 'Alfajores tiernos con relleno de manjar.',
    imageUrl:
        'https://images.unsplash.com/photo-1599785209798-5a54e8c4f3c8?w=600&q=80',
    category: 'Horno',
    durationMinutes: 50,
    author: 'Deliciosos Manjares',
    mediaType: MediaType.video,
    videoUrl: 'assets/videos/Alfajor.mp4',
    ingredients: [
      '200 g harina',
      '100 g mantequilla',
      '50 g azúcar',
      '2 yemas',
      'Manjar al gusto',
      'Coco rallado',
    ],
    steps: [
      'Mezcle harina, mantequilla, azúcar y yemas.',
      'Forme bolitas y aplane ligeramente.',
      'Hornee a 180°C por 15 min.',
      'Rellene con manjar y borde con coco.',
    ],
  ),
  Recipe(
    id: 'r2',
    title: 'Brownie de Chocolate',
    description: 'Brownie húmedo con núcleo de chocolate derretido.',
    imageUrl:
        'https://images.unsplash.com/photo-1606313564200-e75d5e30476c?w=600&q=80',
    category: 'Horno',
    durationMinutes: 40,
    author: 'Deliciosos Manjares',
    mediaType: MediaType.video,
    videoUrl: 'assets/videos/brownie.mp4',
    ingredients: [
      '200 g chocolate oscuro',
      '150 g mantequilla',
      '3 huevos',
      '150 g azúcar',
      '100 g harina',
    ],
    steps: [
      'Derrita chocolate con mantequilla.',
      'Bata huevos con azúcar e integre.',
      'Agregue harina y mezcle.',
      'Hornee a 180°C por 25 min.',
    ],
  ),
  Recipe(
    id: 'r3',
    title: 'Queque Marmoleado',
    description: 'Queque esponjoso con vetas de chocolate.',
    imageUrl:
        'https://images.unsplash.com/photo-1578985545062-69928b1d9587?w=600&q=80',
    category: 'Horno',
    durationMinutes: 55,
    author: 'Deliciosos Manjares',
    mediaType: MediaType.video,
    videoUrl: 'assets/videos/Marmoleado.mp4',
    ingredients: [
      '250 g harina',
      '200 g azúcar',
      '3 huevos',
      '120 ml leche',
      '80 g chocolate derretido',
    ],
    steps: [
      'Bata huevos con azúcar hasta esponjar.',
      'Agregue harina y leche alternando.',
      'Separe parte y mezcle con chocolate.',
      'Hornee a 170°C por 40 min.',
    ],
  ),
  Recipe(
    id: 'r4',
    title: 'Pie de Limón',
    description: 'Pie con cremosa mezcla de limón y base crocante.',
    imageUrl:
        'https://images.unsplash.com/photo-1519915028121-7d3463d20b13?w=600&q=80',
    category: 'Fríos',
    durationMinutes: 45,
    author: 'Deliciosos Manjares',
    mediaType: MediaType.video,
    videoUrl: 'assets/videos/PiedeLimon.mp4',
    ingredients: [
      '200 g galletas trituradas',
      '100 g mantequilla',
      '1 lata leche condensada',
      '3 limones',
      '3 yemas',
    ],
    steps: [
      'Mezcle galletas con mantequilla para la base.',
      'Bata leche condensada, yemas y jugo de limón.',
      'Vierta sobre la base y hornee 15 min.',
      'Refrigere 2 horas antes de servir.',
    ],
  ),
  Recipe(
    id: 'r5',
    title: 'Leche Asada',
    description: 'Postre cremoso y tradicional de leche.',
    imageUrl:
        'https://images.unsplash.com/photo-1488477181946-6428a0291777?w=600&q=80',
    category: 'Fríos',
    durationMinutes: 70,
    author: 'Deliciosos Manjares',
    mediaType: MediaType.video,
    videoUrl: 'assets/videos/LecheAsada.mp4',
    ingredients: [
      '1 litro de leche',
      '200 g azúcar',
      '4 huevos',
      '1 cucharadita esencia de vainilla',
    ],
    steps: [
      'Mezcle leche, azúcar, huevos y vainilla.',
      'Cuele la mezcla en una fuente.',
      'Hornee a baño María a 160°C por 60 min.',
      'Deje enfriar y refrigere.',
    ],
  ),
];

final List<Reel> sampleReels = [
  Reel(
    id: 'v1',
    videoUrl: 'assets/videos/Alfajor.mp4',
    title: 'Alfajores caseros',
    author: '@maria_postres',
    caption: 'El secreto del relleno perfecto 🍪',
  ),
  Reel(
    id: 'v2',
    videoUrl: 'assets/videos/brownie.mp4',
    title: 'Brownie en 60 segundos',
    author: '@dulce_chef',
    caption: 'Centro fundido en cada bocado 🍫',
  ),
  Reel(
    id: 'v3',
    videoUrl: 'assets/videos/Marmoleado.mp4',
    title: 'Marmoleado express',
    author: '@citrus_lover',
    caption: 'Capas perfectas con este truco 🍰',
  ),
  Reel(
    id: 'v4',
    videoUrl: 'assets/videos/PiedeLimon.mp4',
    title: 'Pie de limón fácil',
    author: '@chef_ana',
    caption: 'Acidez y dulzura en una receta 🍋',
  ),
  Reel(
    id: 'v5',
    videoUrl: 'assets/videos/LecheAsada.mp4',
    title: 'Leche asada cremosa',
    author: '@postres_tradicionales',
    caption: 'El postre que nunca falla 🥛',
  ),
];
