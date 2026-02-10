//
//  CalorieDatabase.swift
//  WeightFoodTracker
//

import Foundation

struct CalorieDatabase {
    // Food to calorie mapping (per typical serving)
    // This is a simplified database - in production, use a comprehensive food API
    static let foods: [String: Int] = [
        // Fruits
        "apple": 95,
        "banana": 105,
        "orange": 62,
        "grapes": 104,
        "strawberry": 50,
        "pineapple": 82,
        "mango": 135,
        "watermelon": 46,
        "peach": 59,
        "pear": 102,
        "blueberry": 84,
        "raspberry": 64,
        "cherry": 97,
        "lemon": 17,
        "lime": 20,
        "grapefruit": 52,
        "kiwi": 42,
        "papaya": 120,
        "pomegranate": 234,
        "fig": 37,

        // Vegetables
        "broccoli": 55,
        "carrot": 25,
        "spinach": 23,
        "lettuce": 10,
        "tomato": 22,
        "cucumber": 16,
        "bell pepper": 31,
        "onion": 44,
        "potato": 163,
        "sweet potato": 103,
        "corn": 96,
        "mushroom": 15,
        "zucchini": 33,
        "eggplant": 35,
        "celery": 6,
        "asparagus": 27,
        "cauliflower": 25,
        "cabbage": 22,
        "green beans": 31,
        "peas": 118,

        // Proteins
        "chicken": 335,
        "chicken breast": 165,
        "beef": 250,
        "steak": 271,
        "pork": 242,
        "bacon": 541,
        "ham": 145,
        "turkey": 189,
        "salmon": 208,
        "tuna": 132,
        "shrimp": 99,
        "lobster": 129,
        "crab": 97,
        "fish": 206,
        "egg": 78,
        "eggs": 156,
        "tofu": 144,

        // Dairy
        "milk": 149,
        "cheese": 113,
        "yogurt": 100,
        "greek yogurt": 130,
        "butter": 102,
        "cream cheese": 99,
        "ice cream": 273,
        "cottage cheese": 163,

        // Grains & Bread
        "bread": 79,
        "rice": 206,
        "pasta": 221,
        "spaghetti": 221,
        "noodles": 219,
        "oatmeal": 158,
        "cereal": 150,
        "bagel": 277,
        "croissant": 231,
        "muffin": 426,
        "pancake": 175,
        "waffle": 218,
        "tortilla": 144,
        "pizza": 285,
        "sandwich": 350,
        "burger": 540,
        "hamburger": 540,
        "hot dog": 290,

        // Prepared Foods
        "salad": 150,
        "soup": 150,
        "french fries": 365,
        "fried chicken": 320,
        "taco": 226,
        "burrito": 450,
        "sushi": 350,
        "ramen": 436,
        "curry": 350,
        "stir fry": 280,
        "lasagna": 382,
        "macaroni and cheese": 310,

        // Snacks
        "chips": 152,
        "popcorn": 93,
        "crackers": 78,
        "nuts": 173,
        "almonds": 164,
        "peanuts": 161,
        "cashews": 157,
        "walnuts": 185,
        "pretzel": 108,
        "granola bar": 117,
        "protein bar": 200,

        // Sweets & Desserts
        "cake": 352,
        "cookie": 148,
        "chocolate": 155,
        "brownie": 227,
        "donut": 289,
        "pie": 296,
        "candy": 150,
        "cupcake": 293,
        "cheesecake": 321,

        // Beverages
        "coffee": 2,
        "tea": 2,
        "juice": 112,
        "orange juice": 112,
        "apple juice": 117,
        "soda": 140,
        "smoothie": 250,
        "milkshake": 400,
        "beer": 153,
        "wine": 125,

        // Fast Food Items
        "cheeseburger": 610,
        "big mac": 563,
        "whopper": 657,
        "mcnuggets": 470,
        "fish and chips": 838,
        "fried rice": 238,
        "pad thai": 400,

        // Breakfast Items
        "omelet": 154,
        "omelette": 154,
        "french toast": 229,
        "bacon and eggs": 340,
        "breakfast burrito": 305,
        "hash browns": 170,

        // Condiments (small serving)
        "ketchup": 17,
        "mustard": 3,
        "mayonnaise": 94,
        "salsa": 10,
        "guacamole": 50,
        "hummus": 70
    ]

    static func getCalories(for food: String) -> Int? {
        let normalizedFood = food.lowercased().trimmingCharacters(in: .whitespacesAndNewlines)

        // Direct match
        if let calories = foods[normalizedFood] {
            return calories
        }

        // Partial match - find foods that contain the search term
        for (key, calories) in foods {
            if normalizedFood.contains(key) || key.contains(normalizedFood) {
                return calories
            }
        }

        // Word-by-word match
        let words = normalizedFood.components(separatedBy: " ")
        for word in words where word.count > 2 {
            if let calories = foods[word] {
                return calories
            }
            for (key, calories) in foods {
                if key.contains(word) {
                    return calories
                }
            }
        }

        return nil
    }

    static func searchFoods(matching query: String) -> [(name: String, calories: Int)] {
        let normalizedQuery = query.lowercased()

        return foods
            .filter { $0.key.contains(normalizedQuery) || normalizedQuery.contains($0.key) }
            .map { (name: $0.key.capitalized, calories: $0.value) }
            .sorted { $0.name < $1.name }
    }
}
