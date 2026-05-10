class Const {
  static final Const _instance = Const._internal();

  factory Const() {
    return _instance;
  }

  Const._internal() {
    // init
  }

  final String dbroot = "";
  final String firebaseAndroidAppId =
      "1:683499127522:android:7c0a5293ff4b19c8c014bb";

  final double toolbarIconSize = 32;

  final double minScreenWidth = 320;

  final List<String> foodTypes = ["veg", "non-veg", "has egg"];

  final Map<String, List<String>> inventoryCategories = {
    "Bakery & Breakfast": [
      "Bread & Buns",
      "Breakfast Cereals",
      "Cakes & Pastries",
      "Others",
      "Spreads (Jam, Peanut Butter)",
    ],
    "Beauty & Personal Care": [
      "Bath & Body",
      "Hair Care",
      "Oral Care",
      "Others",
      "Skin Care",
    ],
    "Dairy & Eggs": [
      "Butter & Cheese",
      "Curd & Yogurt",
      "Eggs",
      "Milk & Cream",
      "Others",
    ],
    "Drinks & Beverages": [
      "Juices & Drinks",
      "Others",
      "Soft Drinks",
      "Tea & Coffe",
      "Water",
    ],
    "Frozen Foods": [
      "Frozen Snacks",
      "Frozen Vegetables",
      "Ice Creams",
      "Others",
    ],
    "Household & Cleaning": [
      "Cleaning Tools",
      "Detergents & Laundry",
      "Dishwashing",
      "Garbage & Utility",
      "Others",
      "Surface Cleaners",
    ],
    "Oil & Ghee": ["Ghee", "Vegetable oil"],
    "Others": ["Others"],
    "Snacks & Packaged Foods": [
      "Biscuits & Cookies",
      "Chips & Namkeen",
      "Chocolates & Confectionery",
      "Noodles & Pasta",
      "Others",
    ],
    "Staples (Atta, Rice, Dal)": [
      "Atta & Flours",
      "Dal & Pulses",
      "Others",
      "Rice & Grains",
      "Salt & Sugar",
    ],
  };

  final String rupeeSymbol = "₹";
}
