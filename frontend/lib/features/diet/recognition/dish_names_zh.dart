/// 模型的英文菜名 → 中文名稱(也拿來搜尋 food_ref)。
///
/// 模型認得 2,023 道菜，大部分是國外料理，這裡只收台灣常見的。
/// 沒在表裡的菜，辨識結果會顯示英文、不能點。
///
/// 中文名稱的選法：
/// - 盡量用 food_ref 搜得到的字，例如 Zongzi 用「肉粽」(food_ref 沒有「粽子」)。
/// - food_ref 沒有這道菜(便當、牛肉麵…)還是照實寫中文，
///   點了會顯示「找不到」，使用者可以改用手動輸入。
/// - 好幾個英文對到同一個中文(Fried rice、Yangzhou fried rice → 炒飯)，
///   辨識時會把它們的分數加起來。
///
/// 英文必須跟 assets/models/food_v1_labels.txt 裡的寫法一字不差，
/// test/dish_classifier_test.dart 會檢查。
const Map<String, String> kDishChineseNames = <String, String>{
  // 飯
  'White rice': '白飯',
  'Fried rice': '炒飯',
  'Yangzhou fried rice': '炒飯',
  'American fried rice': '炒飯',
  'Hokkien fried rice': '炒飯',
  'Thai fried rice': '炒飯',
  'Kimchi fried rice': '泡菜炒飯',
  'Omurice': '蛋包飯',
  'Hainanese chicken rice': '海南雞飯',
  'Japanese curry': '咖哩飯',
  'Congee': '粥',
  'Zongzi': '肉粽',
  'Onigiri': '飯糰',
  'Sushi': '壽司',
  'Bento': '便當',

  // 麵、麵食
  'Beef noodle soup': '牛肉麵',
  'Wonton noodles': '餛飩麵',
  'Dandan noodles': '擔擔麵',
  'Oil noodles': '油麵',
  'Hot dry noodles': '乾麵',
  'Shanghai fried noodles': '炒麵',
  'Chow mein': '炒麵',
  'Ramen': '拉麵',
  'Udon': '烏龍麵',
  'Spaghetti': '義大利麵',
  'Dumpling': '水餃',
  'Wonton': '餛飩',
  'Xiaolongbao': '小籠包',
  'Baozi': '包子',
  'Mantou': '饅頭',
  'Youtiao': '油條',
  'Shaobing': '燒餅',
  'Jianbing': '煎餅',

  // 蛋
  'Tea egg': '茶葉蛋',
  'Soy egg': '滷蛋',
  'Century egg': '皮蛋',
  'Chinese steamed eggs': '蒸蛋',
  'Omelette': '煎蛋',
  'Stir-fried tomato and scrambled eggs': '番茄炒蛋',
  'Egg drop soup': '蛋花湯',
  'Tomato and egg soup': '番茄蛋花湯',
  'Oyster omelette': '蚵仔煎',

  // 豆腐、湯、小吃
  'Stinky tofu': '臭豆腐',
  'Mapo doufu': '麻婆豆腐',
  'Douhua': '豆花',
  'Tangyuan': '湯圓',
  'Mooncake': '月餅',
  'Black sesame soup': '芝麻糊',
  'Miso soup': '味噌湯',
  'Fish ball': '魚丸',
  'Meatball': '肉丸',
  'Pork blood soup': '豬血',
  'Duck blood and vermicelli soup': '鴨血',
  'Hot pot': '火鍋',
  'Kimchi': '泡菜',
  'Tempura': '天婦羅',

  // 肉、海鮮
  'Red braised pork belly': '紅燒肉',
  'Twice-cooked pork': '回鍋肉',
  'Sweet and sour pork': '糖醋排骨',
  'Char siu': '叉燒',
  'Kung Pao chicken': '宮保雞丁',
  'White cut chicken': '白斬雞',
  'Soy sauce chicken': '油雞',
  'Chicken curry': '咖哩雞',
  'Fried chicken': '炸雞',
  'Crispy fried chicken': '炸雞',
  'Chicken nugget': '雞塊',
  'Delmonico steak': '牛排',
  'Steak Diane': '牛排',
  'Roast beef': '烤牛肉',
  'Squid': '魷魚',
  'White boiled shrimp': '白蝦',
  'Fish slice': '魚片',

  // 早餐、西式
  'Sandwich': '三明治',
  'Breakfast sandwich': '三明治',
  'Club sandwich': '總匯三明治',
  'Hamburger': '漢堡',
  'Cheeseburger': '漢堡',
  'Veggie burger': '漢堡',
  'Hot dog': '熱狗',
  'French toast': '法式吐司',
  'Pancake': '鬆餅',
  'Waffle': '鬆餅',
  'Baked potato': '馬鈴薯',
  'Garden salad': '生菜',
  'Potato salad': '馬鈴薯沙拉',

  // 甜點
  'Doughnut': '甜甜圈',
  'Cheesecake': '乳酪蛋糕',
  'Cupcake': '杯子蛋糕',
  'Chocolate brownie': '布朗尼',
  'Mango sticky rice': '芒果糯米飯',
};
