/**
 * Firebase Data Populator Script
 * 
 * Run this script from the functions directory to populate Firestore with sample data.
 * 
 * Usage:
 *   cd functions
 *   npm run populate-data
 * 
 * This script will populate:
 * - Categories (Entertainment, Restaurants, Services, etc.)
 * - Businesses with services
 * - Offers (Banner promotions)
 * - Reviews
 * - Sample chats and service requests (for demo)
 */

const admin = require("firebase-admin");

// Initialize Firebase Admin with project ID
admin.initializeApp({
  projectId: "orienta-cn",
});

const db = admin.firestore();

// ============= CATEGORIES DATA =============
const categories = [
  {
    title: "Entertainment",
    title_en: "Entertainment",
    title_ru: "Развлечения",
    title_zh: "娱乐",
    image: "https://images.unsplash.com/photo-1470229722913-7c0e2dbbafd3?w=400&q=80",
    hasImage: true,
    order: 1,
  },
  {
    title: "Restaurants",
    title_en: "Restaurants",
    title_ru: "Рестораны",
    title_zh: "餐厅",
    image: "https://images.unsplash.com/photo-1517248135467-4c7edcad34c4?w=400&q=80",
    hasImage: true,
    order: 2,
  },
  {
    title: "Services",
    title_en: "Services",
    title_ru: "Услуги",
    title_zh: "服务",
    image: "https://images.unsplash.com/photo-1560253023-3ec5d502959f?w=400&q=80",
    hasImage: true,
    order: 3,
  },
  {
    title: "Shops",
    title_en: "Shops",
    title_ru: "Магазины",
    title_zh: "商店",
    image: "https://images.unsplash.com/photo-1441986300917-64674bd600d8?w=400&q=80",
    hasImage: true,
    order: 4,
  },
  {
    title: "Education",
    title_en: "Education",
    title_ru: "Образование",
    title_zh: "教育",
    image: "https://images.unsplash.com/photo-1503676260728-1c00da094a0b?w=400&q=80",
    hasImage: true,
    order: 5,
  },
  {
    title: "Health",
    title_en: "Health",
    title_ru: "Здоровье",
    title_zh: "健康",
    image: "https://images.unsplash.com/photo-1559757148-5c350d0d3c56?w=400&q=80",
    hasImage: true,
    order: 6,
  },
  {
    title: "Beauty",
    title_en: "Beauty",
    title_ru: "Красота",
    title_zh: "美容",
    image: "https://images.unsplash.com/photo-1522337360788-8b13dee7a37e?w=400&q=80",
    hasImage: true,
    order: 7,
  },
  {
    title: "Sports",
    title_en: "Sports",
    title_ru: "Спорт",
    title_zh: "运动",
    image: "https://images.unsplash.com/photo-1534438327276-14e5300c3a48?w=400&q=80",
    hasImage: true,
    order: 8,
  },
  {
    title: "Legal",
    title_en: "Legal",
    title_ru: "Юридические услуги",
    title_zh: "法律服务",
    image: "https://images.unsplash.com/photo-1450101499163-c8848c66ca85?w=400&q=80",
    hasImage: true,
    order: 9,
  },
];

// ============= BUSINESSES DATA WITH SERVICES =============
const businesses = [
  // Popular businesses
  {
    image: "https://images.unsplash.com/photo-1517248135467-4c7edcad34c4?w=800&q=80",
    title: "Русский Ресторан 'Москва'",
    category: "Рестораны",
    description: "Аутентичная русская кухня в центре Шанхая. Борщ, пельмени, блины и многое другое.",
    address: "Нанкинская улица, 123",
    phone: "+86 21 1234 5678",
    website: "https://moscow-restaurant.cn",
    rating: 4.8,
    reviewCount: 127,
    isPopular: true,
    isFeatured: false,
    isRecommended: false,
    isActive: true,
    workingHours: "10:00 - 23:00",
    services: [
      { name: "Бронирование столика", price: 0, duration: null, description: "Забронируйте столик заранее", order: 1 },
      { name: "Банкет", price: 2000, duration: "3 часа", description: "Организация банкетов от 10 человек", order: 2 },
      { name: "Доставка еды", price: 50, duration: "1 час", description: "Доставка по всему Шанхаю", order: 3 },
      { name: "Кейтеринг", price: 500, duration: null, description: "Выездное обслуживание мероприятий", order: 4 },
    ],
    createdAt: admin.firestore.FieldValue.serverTimestamp(),
  },
  {
    image: "https://images.unsplash.com/photo-1470229722913-7c0e2dbbafd3?w=800&q=80",
    title: "Русский Клуб 'Балтика'",
    category: "Развлечения",
    description: "Клуб для русскоязычного сообщества с живой музыкой и тематическими вечеринками.",
    address: "Хуайхайская дорога, 456",
    phone: "+86 21 2345 6789",
    rating: 4.6,
    reviewCount: 89,
    isPopular: true,
    isFeatured: false,
    isRecommended: false,
    isActive: true,
    workingHours: "20:00 - 04:00",
    services: [
      { name: "Бронирование VIP столика", price: 500, duration: null, description: "VIP зона с персональным обслуживанием", order: 1 },
      { name: "Организация мероприятия", price: 3000, duration: null, description: "Корпоративы и дни рождения", order: 2 },
      { name: "Аренда зала", price: 5000, duration: "4 часа", description: "Аренда клуба для частных мероприятий", order: 3 },
    ],
    createdAt: admin.firestore.FieldValue.serverTimestamp(),
  },
  {
    image: "https://images.unsplash.com/photo-1522337360788-8b13dee7a37e?w=800&q=80",
    title: "Русская Парикмахерская 'Стиль'",
    category: "Красота",
    description: "Стрижки и укладки в европейском стиле. Мастера говорят на русском языке.",
    address: "Улица Сычуань, 789",
    phone: "+86 21 3456 7890",
    rating: 4.7,
    reviewCount: 56,
    isPopular: true,
    isFeatured: false,
    isRecommended: false,
    isActive: true,
    workingHours: "09:00 - 20:00",
    services: [
      { name: "Мужская стрижка", price: 150, duration: "30 мин", description: "Классическая или модельная стрижка", order: 1 },
      { name: "Женская стрижка", price: 250, duration: "1 час", description: "Стрижка, укладка", order: 2 },
      { name: "Окрашивание", price: 500, duration: "2 часа", description: "Полное окрашивание волос", order: 3 },
      { name: "Маникюр", price: 120, duration: "45 мин", description: "Классический или аппаратный", order: 4 },
      { name: "Укладка", price: 200, duration: "45 мин", description: "Праздничная укладка", order: 5 },
    ],
    createdAt: admin.firestore.FieldValue.serverTimestamp(),
  },
  {
    image: "https://images.unsplash.com/photo-1441986300917-64674bd600d8?w=800&q=80",
    title: "Магазин 'Русские Товары'",
    category: "Магазины",
    description: "Продукты и товары из России. Широкий ассортимент продуктов питания.",
    address: "Улица Чаншу, 321",
    phone: "+86 21 4567 8901",
    rating: 4.9,
    reviewCount: 203,
    isPopular: true,
    isFeatured: false,
    isRecommended: false,
    isActive: true,
    workingHours: "08:00 - 22:00",
    services: [
      { name: "Доставка продуктов", price: 30, duration: "2 часа", description: "Доставка по Шанхаю от 200 юаней", order: 1 },
      { name: "Предзаказ товаров", price: 0, duration: null, description: "Закажите товары заранее", order: 2 },
      { name: "Корпоративные заказы", price: 0, duration: null, description: "Скидки для компаний", order: 3 },
    ],
    createdAt: admin.firestore.FieldValue.serverTimestamp(),
  },
  {
    image: "https://images.unsplash.com/photo-1503676260728-1c00da094a0b?w=800&q=80",
    title: "Русская Школа Шанхая",
    category: "Образование",
    description: "Обучение для детей и взрослых по российской программе.",
    address: "Улица Хэншань, 654",
    phone: "+86 21 5678 9012",
    rating: 4.8,
    reviewCount: 145,
    isPopular: true,
    isFeatured: false,
    isRecommended: false,
    isActive: true,
    workingHours: "08:00 - 18:00",
    services: [
      { name: "Запись в школу", price: 0, duration: null, description: "Консультация и запись", order: 1 },
      { name: "Репетитор по русскому", price: 300, duration: "1 час", description: "Индивидуальные занятия", order: 2 },
      { name: "Подготовка к ЕГЭ", price: 400, duration: "1.5 часа", description: "Подготовка к экзаменам", order: 3 },
      { name: "Курсы китайского", price: 250, duration: "1 час", description: "Для русскоязычных студентов", order: 4 },
    ],
    createdAt: admin.firestore.FieldValue.serverTimestamp(),
  },
  {
    image: "https://images.unsplash.com/photo-1576091160550-2173dba999ef?w=800&q=80",
    title: "Русский Медицинский Центр",
    category: "Здоровье",
    description: "Медицинские услуги на русском языке. Опытные врачи, современное оборудование.",
    address: "Улица Фусин, 987",
    phone: "+86 21 6789 0123",
    rating: 4.9,
    reviewCount: 178,
    isPopular: true,
    isFeatured: false,
    isRecommended: false,
    isActive: true,
    workingHours: "08:00 - 20:00",
    services: [
      { name: "Консультация терапевта", price: 400, duration: "30 мин", description: "Первичный осмотр", order: 1 },
      { name: "Педиатр", price: 450, duration: "30 мин", description: "Осмотр детей", order: 2 },
      { name: "Стоматолог", price: 300, duration: "30 мин", description: "Осмотр и лечение зубов", order: 3 },
      { name: "УЗИ", price: 350, duration: "20 мин", description: "Ультразвуковое исследование", order: 4 },
      { name: "Анализы", price: 200, duration: "15 мин", description: "Забор крови и анализы", order: 5 },
      { name: "Вызов врача на дом", price: 800, duration: "1 час", description: "Врач приедет к вам", order: 6 },
    ],
    createdAt: admin.firestore.FieldValue.serverTimestamp(),
  },
  // Featured businesses
  {
    image: "https://images.unsplash.com/photo-1450101499163-c8848c66ca85?w=800&q=80",
    title: "Русский Юридический Центр",
    category: "Юридические услуги",
    description: "Юридические консультации на русском языке. Визы, бизнес, недвижимость.",
    address: "Улица Цзюлу, 333",
    phone: "+86 21 9012 3456",
    rating: 4.8,
    reviewCount: 67,
    isPopular: false,
    isFeatured: true,
    isRecommended: false,
    isActive: true,
    workingHours: "09:00 - 18:00",
    services: [
      { name: "Консультация юриста", price: 500, duration: "1 час", description: "Первичная консультация", order: 1 },
      { name: "Оформление визы", price: 1500, duration: null, description: "Помощь с визовыми документами", order: 2 },
      { name: "Регистрация компании", price: 5000, duration: null, description: "Открытие бизнеса в Китае", order: 3 },
      { name: "Сопровождение сделок", price: 2000, duration: null, description: "Юридическое сопровождение", order: 4 },
      { name: "Перевод документов", price: 150, duration: null, description: "Нотариальный перевод", order: 5 },
    ],
    createdAt: admin.firestore.FieldValue.serverTimestamp(),
  },
  {
    image: "https://images.unsplash.com/photo-1555396273-367ea4eb4db5?w=800&q=80",
    title: "Русское Кафе 'Самовар'",
    category: "Рестораны",
    description: "Уютное кафе с русской выпечкой и чаем. Домашняя атмосфера.",
    address: "Улица Тяньпин, 222",
    phone: "+86 21 8901 2345",
    rating: 4.6,
    reviewCount: 134,
    isPopular: false,
    isFeatured: true,
    isRecommended: false,
    isActive: true,
    workingHours: "08:00 - 21:00",
    services: [
      { name: "Бронирование", price: 0, duration: null, description: "Забронируйте столик", order: 1 },
      { name: "Торт на заказ", price: 300, duration: "1 день", description: "Торты ручной работы", order: 2 },
      { name: "Кейтеринг", price: 400, duration: null, description: "Выпечка для мероприятий", order: 3 },
    ],
    createdAt: admin.firestore.FieldValue.serverTimestamp(),
  },
  // Recommended businesses
  {
    image: "https://images.unsplash.com/photo-1534438327276-14e5300c3a48?w=800&q=80",
    title: "Русский Фитнес Клуб",
    category: "Спорт",
    description: "Тренажерный зал и групповые занятия. Тренеры говорят на русском.",
    address: "Улица Синхуа, 444",
    phone: "+86 21 0123 4567",
    rating: 4.5,
    reviewCount: 78,
    isPopular: false,
    isFeatured: false,
    isRecommended: true,
    isActive: true,
    workingHours: "06:00 - 23:00",
    services: [
      { name: "Персональная тренировка", price: 300, duration: "1 час", description: "Индивидуальное занятие с тренером", order: 1 },
      { name: "Абонемент на месяц", price: 800, duration: null, description: "Безлимитное посещение", order: 2 },
      { name: "Групповое занятие", price: 100, duration: "1 час", description: "Йога, пилатес, аэробика", order: 3 },
      { name: "Составление программы", price: 500, duration: "1 час", description: "Индивидуальная программа тренировок", order: 4 },
    ],
    createdAt: admin.firestore.FieldValue.serverTimestamp(),
  },
  {
    image: "https://images.unsplash.com/photo-1454165804606-c3d57bc86b40?w=800&q=80",
    title: "Русский Переводчик",
    category: "Услуги",
    description: "Услуги перевода и сопровождения. Письменный и устный перевод.",
    address: "Улица Цзянсу, 666",
    phone: "+86 21 2345 6789",
    rating: 4.7,
    reviewCount: 112,
    isPopular: false,
    isFeatured: false,
    isRecommended: true,
    isActive: true,
    workingHours: "09:00 - 19:00",
    services: [
      { name: "Устный перевод", price: 500, duration: "1 час", description: "Сопровождение на встречах", order: 1 },
      { name: "Письменный перевод", price: 100, duration: null, description: "1000 знаков", order: 2 },
      { name: "Нотариальный перевод", price: 200, duration: null, description: "Заверенный перевод документов", order: 3 },
      { name: "Сопровождение в больнице", price: 400, duration: "2 часа", description: "Помощь с медицинскими вопросами", order: 4 },
    ],
    createdAt: admin.firestore.FieldValue.serverTimestamp(),
  },
];

// ============= OFFERS DATA =============
const offers = [
  {
    image: "https://images.unsplash.com/photo-1555396273-367ea4eb4db5?w=800&q=80",
    title: "Discover New Restaurants",
    title_ru: "Откройте новые рестораны",
    title_zh: "发现新餐厅",
    style: "style1",
    isActive: true,
    order: 1,
    createdAt: admin.firestore.FieldValue.serverTimestamp(),
  },
  {
    image: "https://images.unsplash.com/photo-1470229722913-7c0e2dbbafd3?w=800&q=80",
    title: "Entertainment Deals",
    title_ru: "Развлечения со скидкой",
    title_zh: "娱乐优惠",
    discountPercent: 50,
    style: "style2",
    isActive: true,
    order: 2,
    createdAt: admin.firestore.FieldValue.serverTimestamp(),
  },
  {
    image: "https://images.unsplash.com/photo-1517248135467-4c7edcad34c4?w=800&q=80",
    title: "Restaurant Week",
    title_ru: "Неделя ресторанов",
    title_zh: "餐厅周",
    discountPercent: 30,
    style: "style3",
    isActive: true,
    order: 3,
    createdAt: admin.firestore.FieldValue.serverTimestamp(),
  },
  {
    image: "https://images.unsplash.com/photo-1522337360788-8b13dee7a37e?w=800&q=80",
    title: "Beauty Services",
    title_ru: "Услуги красоты",
    title_zh: "美容服务",
    discountPercent: 20,
    style: "style4",
    isActive: true,
    order: 4,
    createdAt: admin.firestore.FieldValue.serverTimestamp(),
  },
];

// ============= REVIEWS DATA =============
const reviewsData = [
  {
    userName: "Алексей Петров",
    rating: 5.0,
    reviewText: "Отличное место! Очень вкусная еда и приятная атмосфера. Обязательно вернусь снова.",
    createdAt: admin.firestore.Timestamp.fromDate(new Date(Date.now() - 2 * 24 * 60 * 60 * 1000)),
  },
  {
    userName: "Maria Chen",
    rating: 4.0,
    reviewText: "Good service and nice environment. The food was delicious but a bit expensive.",
    createdAt: admin.firestore.Timestamp.fromDate(new Date(Date.now() - 7 * 24 * 60 * 60 * 1000)),
  },
  {
    userName: "Иван Сидоров",
    rating: 5.0,
    reviewText: "Прекрасный ресторан с аутентичной русской кухней. Персонал очень дружелюбный.",
    createdAt: admin.firestore.Timestamp.fromDate(new Date(Date.now() - 3 * 24 * 60 * 60 * 1000)),
  },
  {
    userName: "Li Wei",
    rating: 4.5,
    reviewText: "环境很好，食物也很美味。价格合理，值得推荐。",
    createdAt: admin.firestore.Timestamp.fromDate(new Date(Date.now() - 5 * 24 * 60 * 60 * 1000)),
  },
  {
    userName: "Елена Волкова",
    rating: 5.0,
    reviewText: "Прекрасная парикмахерская! Мастера профессионалы, результат всегда отличный.",
    createdAt: admin.firestore.Timestamp.fromDate(new Date(Date.now() - 10 * 24 * 60 * 60 * 1000)),
  },
  {
    userName: "Kate Johnson",
    rating: 4.5,
    reviewText: "Finally found a salon that understands Western hair! Great service.",
    createdAt: admin.firestore.Timestamp.fromDate(new Date(Date.now() - 14 * 24 * 60 * 60 * 1000)),
  },
];

// ============= HELPER FUNCTIONS =============

async function clearCollection(collectionName) {
  console.log(`🗑️  Clearing existing ${collectionName}...`);
  const snapshot = await db.collection(collectionName).get();
  
  if (snapshot.empty) {
    console.log(`   Collection ${collectionName} is already empty.`);
    return;
  }

  const batch = db.batch();
  snapshot.docs.forEach((doc) => {
    batch.delete(doc.ref);
  });
  await batch.commit();
  console.log(`   Deleted ${snapshot.size} documents from ${collectionName}.`);
}

async function populateCollection(collectionName, data) {
  console.log(`📝 Populating ${collectionName}...`);
  
  const batch = db.batch();
  const docIds = [];
  data.forEach((item) => {
    const docRef = db.collection(collectionName).doc();
    docIds.push(docRef.id);
    batch.set(docRef, item);
  });
  
  await batch.commit();
  console.log(`   ✅ Added ${data.length} documents to ${collectionName}.`);
  return docIds;
}

async function populateBusinessesWithServices() {
  console.log(`📝 Populating businesses with services...`);
  
  const businessIds = [];
  
  for (const business of businesses) {
    const { services, ...businessData } = business;
    
    // Create business document
    const businessRef = db.collection("businesses").doc();
    businessIds.push(businessRef.id);
    await businessRef.set(businessData);
    
    // Add services as subcollection
    if (services && services.length > 0) {
      for (const service of services) {
        await businessRef.collection("services").add({
          ...service,
          createdAt: admin.firestore.FieldValue.serverTimestamp(),
        });
      }
    }
  }
  
  console.log(`   ✅ Added ${businesses.length} businesses with services.`);
  return businessIds;
}

async function populateReviews(businessIds) {
  console.log(`📝 Populating reviews...`);
  
  const batch = db.batch();
  let reviewCount = 0;
  
  reviewsData.forEach((review, index) => {
    const businessIndex = index % Math.min(3, businessIds.length);
    const businessId = businessIds[businessIndex];
    
    const docRef = db.collection("reviews").doc();
    batch.set(docRef, {
      ...review,
      businessId: businessId,
    });
    reviewCount++;
  });
  
  await batch.commit();
  console.log(`   ✅ Added ${reviewCount} reviews.`);
}

// ============= MAIN FUNCTION =============

async function main() {
  console.log("🚀 Starting Firebase data population...\n");
  
  try {
    // Clear existing data
    await clearCollection("categories");
    await clearCollection("businesses");
    await clearCollection("offers");
    await clearCollection("reviews");
    await clearCollection("chats");
    await clearCollection("serviceRequests");
    await clearCollection("notifications");
    
    console.log("");
    
    // Populate new data
    await populateCollection("categories", categories);
    const businessIds = await populateBusinessesWithServices();
    await populateCollection("offers", offers);
    await populateReviews(businessIds);
    
    console.log("\n✅ All data populated successfully!");
    console.log("\n📋 Summary:");
    console.log(`   - Categories: ${categories.length}`);
    console.log(`   - Businesses: ${businesses.length}`);
    console.log(`   - Offers: ${offers.length}`);
    console.log(`   - Reviews: ${reviewsData.length}`);
    
    console.log("\n📡 API Endpoints available at:");
    console.log("   - GET  /api/businesses");
    console.log("   - GET  /api/businesses/:id");
    console.log("   - GET  /api/businesses/:id/services");
    console.log("   - GET  /api/categories");
    console.log("   - POST /api/chats");
    console.log("   - POST /api/service-requests");
    console.log("   - GET  /api/notifications");
    
  } catch (error) {
    console.error("❌ Error populating data:", error);
    process.exit(1);
  }
  
  process.exit(0);
}

// Run the script
main();

