class CategoryModel {
  final String title;
  final String? image, svgSrc;
  final List<CategoryModel>? subCategories;

  CategoryModel({
    required this.title,
    this.image,
    this.svgSrc,
    this.subCategories,
  });
}

final List<CategoryModel> demoCategoriesWithImage = [
  CategoryModel(title: "Развлечения", image: "https://images.unsplash.com/photo-1470229722913-7c0e2dbbafd3?w=400&q=80"),
  CategoryModel(title: "Рестораны", image: "https://images.unsplash.com/photo-1517248135467-4c7edcad34c4?w=400&q=80"),
  CategoryModel(title: "Услуги", image: "https://images.unsplash.com/photo-1560253023-3ec5d502959f?w=400&q=80"),
  CategoryModel(title: "Магазины", image: "https://images.unsplash.com/photo-1441986300917-64674bd600d8?w=400&q=80"),
  CategoryModel(title: "Бизнесы", image: "https://images.unsplash.com/photo-1454165804606-c3d57bc86b40?w=400&q=80"),
  CategoryModel(title: "Образование", image: "https://images.unsplash.com/photo-1503676260728-1c00da094a0b?w=400&q=80"),
  CategoryModel(title: "Здоровье", image: "https://images.unsplash.com/photo-1559757148-5c350d0d3c56?w=400&q=80"),
  CategoryModel(title: "Спорт", image: "https://images.unsplash.com/photo-1534438327276-14e5300c3a48?w=400&q=80"),
  CategoryModel(title: "Красота", image: "https://images.unsplash.com/photo-1522337360788-8b13dee7a37e?w=400&q=80"),
];

final List<CategoryModel> demoCategories = [
  CategoryModel(
    title: "Развлечения",
    svgSrc: "assets/icons/Sale.svg",
    subCategories: [
      CategoryModel(title: "Все развлечения"),
      CategoryModel(title: "Клубы"),
      CategoryModel(title: "Театры"),
      CategoryModel(title: "Кинотеатры"),
      CategoryModel(title: "Концерты"),
    ],
  ),
  CategoryModel(
    title: "Рестораны и Кафе",
    svgSrc: "assets/icons/Man&Woman.svg",
    subCategories: [
      CategoryModel(title: "Все рестораны"),
      CategoryModel(title: "Русская кухня"),
      CategoryModel(title: "Европейская кухня"),
    ],
  ),
  CategoryModel(
    title: "Услуги",
    svgSrc: "assets/icons/Child.svg",
    subCategories: [
      CategoryModel(title: "Все услуги"),
      CategoryModel(title: "Медицина"),
      CategoryModel(title: "Юридические"),
      CategoryModel(title: "Образование"),
    ],
  ),
  CategoryModel(
    title: "Бизнесы",
    svgSrc: "assets/icons/Accessories.svg",
    subCategories: [
      CategoryModel(title: "Все бизнесы"),
      CategoryModel(title: "Магазины"),
      CategoryModel(title: "Сервисы"),
    ],
  ),
];
