// Part 5: MongoDB — Product Catalog

// 5.1
use('ECommerce');

db.products.drop();
db.reviews.drop();

// 5.2
db.products.insertMany([
  // Laptops (11)
  { Name: 'Dell XPS 15', Price: 65000, Stock: 12, Category: 'Laptops', Brand: 'Dell', CreatedAt: new Date('2026-01-10'), IsActive: true, Discount: 5, Specs: { RAM: 16, Processor: 'Intel Core i7-13700H', Storage: '512GB NVMe SSD' } },
  { Name: 'MacBook Pro 14', Price: 92000, Stock: 8, Category: 'Laptops', Brand: 'Apple', CreatedAt: new Date('2026-01-12'), IsActive: true, Specs: { RAM: 18, Processor: 'Apple M3 Pro', Storage: '512GB SSD' } },
  { Name: 'Lenovo ThinkPad X1 Carbon', Price: 74000, Stock: 10, Category: 'Laptops', Brand: 'Lenovo', CreatedAt: new Date('2026-01-14'), IsActive: true, Specs: { RAM: 16, Processor: 'Intel Core i7-1365U', Storage: '1TB SSD' } },
  { Name: 'HP Pavilion 15', Price: 32000, Stock: 20, Category: 'Laptops', Brand: 'HP', CreatedAt: new Date('2026-01-15'), IsActive: true, Discount: 10, Specs: { RAM: 8, Processor: 'Intel Core i5-1335U', Storage: '512GB SSD' } },
  { Name: 'Asus ROG Strix G16', Price: 78000, Stock: 6, Category: 'Laptops', Brand: 'Asus', CreatedAt: new Date('2026-01-18'), IsActive: true, Specs: { RAM: 32, Processor: 'Intel Core i9-13980HX', Storage: '1TB NVMe SSD' } },
  { Name: 'Acer Aspire 5', Price: 24500, Stock: 15, Category: 'Laptops', Brand: 'Acer', CreatedAt: new Date('2026-01-20'), IsActive: true, Specs: { RAM: 8, Processor: 'AMD Ryzen 5 7530U', Storage: '512GB SSD' } },
  { Name: 'Lenovo IdeaPad Slim 3', Price: 22000, Stock: 0, Category: 'Laptops', Brand: 'Lenovo', CreatedAt: new Date('2026-01-22'), IsActive: false, Specs: { RAM: 8, Processor: 'Intel Core i3-1215U', Storage: '256GB SSD' } },
  { Name: 'MSI Katana 15', Price: 58000, Stock: 9, Category: 'Laptops', Brand: 'MSI', CreatedAt: new Date('2026-01-25'), IsActive: true, Specs: { RAM: 16, Processor: 'Intel Core i7-13620H', Storage: '1TB SSD' } },
  { Name: 'MacBook Air 13 M2', Price: 54000, Stock: 14, Category: 'Laptops', Brand: 'Apple', CreatedAt: new Date('2026-01-27'), IsActive: true, Discount: 7, Specs: { RAM: 8, Processor: 'Apple M2', Storage: '256GB SSD' } },
  { Name: 'Dell Inspiron 16', Price: 41000, Stock: 11, Category: 'Laptops', Brand: 'Dell', CreatedAt: new Date('2026-01-29'), IsActive: true, Specs: { RAM: 16, Processor: 'AMD Ryzen 7 7730U', Storage: '512GB SSD' } },
  { Name: 'HP Spectre x360', Price: 69000, Stock: 5, Category: 'Laptops', Brand: 'HP', CreatedAt: new Date('2026-02-01'), IsActive: true, Specs: { RAM: 16, Processor: 'Intel Core Ultra 7', Storage: '1TB SSD' } },

  // Clothes (11)
  { Name: 'Classic Cotton T-Shirt', Price: 450, Stock: 50, Category: 'Clothes', Brand: 'Zara', CreatedAt: new Date('2026-02-02'), IsActive: true, Discount: 15, AvailableSizes: ['S', 'M', 'L', 'XL'], AvailableColors: ['Black', 'White', 'Gray'], Material: 'Cotton' },
  { Name: 'Slim Fit Denim Jeans', Price: 1200, Stock: 35, Category: 'Clothes', Brand: 'Levis', CreatedAt: new Date('2026-02-03'), IsActive: true, AvailableSizes: ['M', 'L', 'XL'], AvailableColors: ['Blue', 'Black'], Material: 'Denim' },
  { Name: 'Winter Fleece Hoodie', Price: 1400, Stock: 25, Category: 'Clothes', Brand: 'H&M', CreatedAt: new Date('2026-02-04'), IsActive: true, AvailableSizes: ['S', 'M', 'L'], AvailableColors: ['Black', 'Olive', 'White'], Material: 'Fleece' },
  { Name: 'Linen Summer Shirt', Price: 950, Stock: 18, Category: 'Clothes', Brand: 'Massimo Dutti', CreatedAt: new Date('2026-02-05'), IsActive: true, AvailableSizes: ['M', 'L'], AvailableColors: ['Beige', 'White'], Material: 'Linen' },
  { Name: 'Sports Running Jacket', Price: 2100, Stock: 14, Category: 'Clothes', Brand: 'Nike', CreatedAt: new Date('2026-02-06'), IsActive: true, Discount: 10, AvailableSizes: ['S', 'M', 'L', 'XL'], AvailableColors: ['Black', 'Red'], Material: 'Polyester' },
  { Name: 'Polo Collar Shirt', Price: 780, Stock: 40, Category: 'Clothes', Brand: 'Lacoste', CreatedAt: new Date('2026-02-07'), IsActive: true, AvailableSizes: ['S', 'M', 'L'], AvailableColors: ['Green', 'White', 'Blue'], Material: 'Cotton' },
  { Name: 'Chino Casual Pants', Price: 1100, Stock: 28, Category: 'Clothes', Brand: 'Pull&Bear', CreatedAt: new Date('2026-02-08'), IsActive: true, AvailableSizes: ['M', 'L', 'XL'], AvailableColors: ['Khaki', 'Black'], Material: 'Cotton Twill' },
  { Name: 'Wool Crewneck Sweater', Price: 1650, Stock: 0, Category: 'Clothes', Brand: 'Mango', CreatedAt: new Date('2026-02-09'), IsActive: false, AvailableSizes: ['M', 'L'], AvailableColors: ['Gray', 'Brown'], Material: 'Wool' },
  { Name: 'Oversized Graphic Tee', Price: 550, Stock: 45, Category: 'Clothes', Brand: 'Bershka', CreatedAt: new Date('2026-02-10'), IsActive: true, AvailableSizes: ['S', 'M', 'L', 'XL'], AvailableColors: ['Black', 'White'], Material: 'Cotton' },
  { Name: 'Training Track Pants', Price: 980, Stock: 30, Category: 'Clothes', Brand: 'Adidas', CreatedAt: new Date('2026-02-11'), IsActive: true, AvailableSizes: ['S', 'M', 'L'], AvailableColors: ['Black', 'Blue'], Material: 'Polyester' },
  { Name: 'Puffer Winter Vest', Price: 1850, Stock: 12, Category: 'Clothes', Brand: 'Uniqlo', CreatedAt: new Date('2026-02-12'), IsActive: true, AvailableSizes: ['M', 'L', 'XL'], AvailableColors: ['Black', 'Green'], Material: 'Nylon' },

  // Books (10)
  { Name: 'Clean Code', Price: 850, Stock: 22, Category: 'Books', Brand: 'Prentice Hall', CreatedAt: new Date('2026-02-13'), IsActive: true, Discount: 5, Details: { Author: 'Robert C. Martin', Pages: 464, Language: 'English' } },
  { Name: 'Designing Data-Intensive Applications', Price: 1250, Stock: 16, Category: 'Books', Brand: 'OReilly', CreatedAt: new Date('2026-02-14'), IsActive: true, Details: { Author: 'Martin Kleppmann', Pages: 616, Language: 'English' } },
  { Name: 'The Pragmatic Programmer', Price: 920, Stock: 19, Category: 'Books', Brand: 'Addison-Wesley', CreatedAt: new Date('2026-02-15'), IsActive: true, Details: { Author: 'David Thomas & Andrew Hunt', Pages: 352, Language: 'English' } },
  { Name: 'CLR via C#', Price: 1100, Stock: 10, Category: 'Books', Brand: 'Microsoft Press', CreatedAt: new Date('2026-02-16'), IsActive: true, Details: { Author: 'Jeffrey Richter', Pages: 896, Language: 'English' } },
  { Name: 'Domain-Driven Design', Price: 1180, Stock: 9, Category: 'Books', Brand: 'Addison-Wesley', CreatedAt: new Date('2026-02-17'), IsActive: true, Details: { Author: 'Eric Evans', Pages: 560, Language: 'English' } },
  { Name: 'Database Internals', Price: 1050, Stock: 12, Category: 'Books', Brand: 'OReilly', CreatedAt: new Date('2026-02-18'), IsActive: true, Details: { Author: 'Alex Petrov', Pages: 373, Language: 'English' } },
  { Name: 'Grokking Algorithms', Price: 780, Stock: 27, Category: 'Books', Brand: 'Manning', CreatedAt: new Date('2026-02-19'), IsActive: true, Discount: 10, Details: { Author: 'Aditya Bhargava', Pages: 256, Language: 'English' } },
  { Name: 'C# 12 in a Nutshell', Price: 1320, Stock: 14, Category: 'Books', Brand: 'OReilly', CreatedAt: new Date('2026-02-20'), IsActive: true, Details: { Author: 'Joseph Albahari', Pages: 1070, Language: 'English' } },
  { Name: 'Refactoring', Price: 990, Stock: 11, Category: 'Books', Brand: 'Addison-Wesley', CreatedAt: new Date('2026-02-21'), IsActive: true, Details: { Author: 'Martin Fowler', Pages: 448, Language: 'English' } },
  { Name: 'SQL Performance Explained', Price: 640, Stock: 0, Category: 'Books', Brand: 'Markus Winand', CreatedAt: new Date('2026-02-22'), IsActive: false, Details: { Author: 'Markus Winand', Pages: 204, Language: 'English' } }
]);

print('Total products after 5.2:', db.products.countDocuments());

// 5.3.1 Only name and price of every product
print('--- 5.3.1 ---');
printjson(db.products.find({}, { _id: 0, Name: 1, Price: 1 }).toArray());

// 5.3.2 Price within a range (e.g. 800 to 1500)
print('--- 5.3.2 ---');
printjson(db.products.find({ Price: { $gte: 800, $lte: 1500 } }, { Name: 1, Price: 1, Category: 1 }).toArray());

// 5.3.3 Category is Laptops or Books
print('--- 5.3.3 ---');
printjson(db.products.find({ Category: { $in: ['Laptops', 'Books'] } }, { Name: 1, Category: 1, Price: 1 }).toArray());

// 5.3.4 Name contains a word (e.g. "Cotton" or "Pro")
print('--- 5.3.4 ---');
printjson(db.products.find({ Name: { $regex: /Pro/i } }, { Name: 1, Category: 1, Price: 1 }).toArray());

// 5.3.5 Laptops with RAM >= 16 GB (nested field)
print('--- 5.3.5 ---');
printjson(db.products.find({ Category: 'Laptops', 'Specs.RAM': { $gte: 16 } }, { Name: 1, Specs: 1, Price: 1 }).toArray());

// 5.3.6 Clothes in a given size and color (arrays: Size "M" and Color "Black")
print('--- 5.3.6 ---');
printjson(db.products.find({ Category: 'Clothes', AvailableSizes: 'M', AvailableColors: 'Black' }, { Name: 1, AvailableSizes: 1, AvailableColors: 1 }).toArray());

// 5.3.7 Products missing a given field (Discount missing)
print('--- 5.3.7 ---');
print('Missing Discount count:', db.products.countDocuments({ Discount: { $exists: false } }));

// 5.3.8 Page 2, 5 per page, price high -> low
print('--- 5.3.8 ---');
printjson(db.products.find({}, { Name: 1, Price: 1, Category: 1 }).sort({ Price: -1 }).skip(5).limit(5).toArray());

// 5.4.1 Insert several products in one operation
db.products.insertMany([
  { Name: 'Asus Zenbook 14', Price: 48000, Stock: 7, Category: 'Laptops', Brand: 'Asus', CreatedAt: new Date(), IsActive: true, Specs: { RAM: 16, Processor: 'Intel Core Ultra 5', Storage: '512GB SSD' } },
  { Name: 'Cotton Hoodie Essential', Price: 1300, Stock: 22, Category: 'Clothes', Brand: 'H&M', CreatedAt: new Date(), IsActive: true, AvailableSizes: ['S', 'M', 'L'], AvailableColors: ['Black', 'White'], Material: 'Cotton' }
]);
print('--- 5.4.1 Inserted count:', db.products.countDocuments({ Name: { $in: ['Asus Zenbook 14', 'Cotton Hoodie Essential'] } }));

// 5.4.2 All laptops: price +10%
db.products.updateMany({ Category: 'Laptops' }, { $mul: { Price: 1.10 } });
print('--- 5.4.2 Dell XPS 15 new price:', db.products.findOne({ Name: 'Dell XPS 15' }).Price);

// 5.4.3 One product: stock -2
db.products.updateOne({ Name: 'Dell XPS 15' }, { $inc: { Stock: -2 } });
print('--- 5.4.3 Dell XPS 15 new stock:', db.products.findOne({ Name: 'Dell XPS 15' }).Stock);

// 5.4.4 Clothing: add a color (no duplicates)
db.products.updateMany({ Category: 'Clothes' }, { $addToSet: { AvailableColors: 'Navy' } });
print('--- 5.4.4 Classic Cotton T-Shirt colors:', db.products.findOne({ Name: 'Classic Cotton T-Shirt' }).AvailableColors);

// 5.4.5 Clothing: remove a color
db.products.updateMany({ Category: 'Clothes' }, { $pull: { AvailableColors: 'White' } });
print('--- 5.4.5 Classic Cotton T-Shirt colors after pull:', db.products.findOne({ Name: 'Classic Cotton T-Shirt' }).AvailableColors);

// 5.4.6 Delete all inactive and out-of-stock products
const delRes = db.products.deleteMany({ IsActive: false, Stock: 0 });
print('--- 5.4.6 Deleted inactive & out-of-stock:', delRes.deletedCount, 'Remaining:', db.products.countDocuments());

// 5.5.1 Count and average price per category
print('--- 5.5.1 ---');
printjson(db.products.aggregate([
  { $group: { _id: '$Category', ProductCount: { $sum: 1 }, AvgPrice: { $avg: '$Price' } } },
  { $sort: { _id: 1 } }
]).toArray());

// 5.5.2 Min and max price overall
print('--- 5.5.2 ---');
printjson(db.products.aggregate([
  { $group: { _id: null, MinPrice: { $min: '$Price' }, MaxPrice: { $max: '$Price' } } }
]).toArray());

// 5.5.3 Inventory value (Price x Stock) per category, highest first
print('--- 5.5.3 ---');
printjson(db.products.aggregate([
  { $group: { _id: '$Category', InventoryValue: { $sum: { $multiply: ['$Price', '$Stock'] } } } },
  { $sort: { InventoryValue: -1 } }
]).toArray());

// 5.5.4 Categories with more than 5 products
print('--- 5.5.4 ---');
printjson(db.products.aggregate([
  { $group: { _id: '$Category', ProductCount: { $sum: 1 } } },
  { $match: { ProductCount: { $gt: 5 } } }
]).toArray());

// 5.6 Relationships
const p1 = db.products.findOne({ Name: 'Dell XPS 15' })._id;
const p2 = db.products.findOne({ Name: 'MacBook Pro 14' })._id;
const p3 = db.products.findOne({ Name: 'Clean Code' })._id;
const p4 = db.products.findOne({ Name: 'Classic Cotton T-Shirt' })._id;
const p5 = db.products.findOne({ Name: 'Designing Data-Intensive Applications' })._id;

db.reviews.insertMany([
  { ProductId: p1, CustomerName: 'Omar Ali', Rating: 5, Comment: 'Great screen and fast SSD', CreatedAt: new Date('2026-03-01') },
  { ProductId: p1, CustomerName: 'Sara Adel', Rating: 4, Comment: 'Solid build quality', CreatedAt: new Date('2026-03-02') },
  { ProductId: p1, CustomerName: 'Kareem Nabil', Rating: 5, Comment: 'Handles heavy Visual Studio builds easily', CreatedAt: new Date('2026-03-03') },
  { ProductId: p1, CustomerName: 'Mona Tarek', Rating: 4, Comment: 'Battery is good for coding', CreatedAt: new Date('2026-03-04') },
  { ProductId: p2, CustomerName: 'Youssef Sami', Rating: 5, Comment: 'Silent and super fast M3 Pro', CreatedAt: new Date('2026-03-05') },
  { ProductId: p2, CustomerName: 'Hana Sherif', Rating: 5, Comment: 'Best display I have used', CreatedAt: new Date('2026-03-06') },
  { ProductId: p2, CustomerName: 'Ziad Hany', Rating: 4, Comment: 'Pricey but worth it', CreatedAt: new Date('2026-03-07') },
  { ProductId: p3, CustomerName: 'Ammar Yasser', Rating: 5, Comment: 'Must read for every backend developer', CreatedAt: new Date('2026-03-08') },
  { ProductId: p3, CustomerName: 'Nour Hassan', Rating: 5, Comment: 'Very practical examples', CreatedAt: new Date('2026-03-09') },
  { ProductId: p3, CustomerName: 'Salma Gamal', Rating: 4, Comment: 'Clear principles on clean functions', CreatedAt: new Date('2026-03-10') },
  { ProductId: p4, CustomerName: 'Tarek Kamel', Rating: 4, Comment: 'Comfortable fabric', CreatedAt: new Date('2026-03-11') },
  { ProductId: p4, CustomerName: 'Dina Emad', Rating: 3, Comment: 'Good fit but shrinks slightly', CreatedAt: new Date('2026-03-12') },
  { ProductId: p4, CustomerName: 'Ali Mostafa', Rating: 5, Comment: 'Great value for daily wear', CreatedAt: new Date('2026-03-13') },
  { ProductId: p5, CustomerName: 'Khaled Wagdy', Rating: 5, Comment: 'Best distributed systems book', CreatedAt: new Date('2026-03-14') },
  { ProductId: p5, CustomerName: 'Laila Amr', Rating: 5, Comment: 'Explains replication and partitioning clearly', CreatedAt: new Date('2026-03-15') },
  { ProductId: p5, CustomerName: 'Mahmoud Reda', Rating: 4, Comment: 'Deep technical detail', CreatedAt: new Date('2026-03-16') }
]);

// All reviews of one product (Dell XPS 15)
print('--- 5.6 Reviews of Dell XPS 15 ---');
printjson(db.reviews.find({ ProductId: p1 }).toArray());

// Products with their reviews using $lookup
print('--- 5.6 Products with $lookup reviews ---');
printjson(db.products.aggregate([
  { $lookup: { from: 'reviews', localField: '_id', foreignField: 'ProductId', as: 'reviews' } },
  { $project: { Name: 1, Category: 1, reviews: { CustomerName: 1, Rating: 1, Comment: 1 } } }
]).toArray());

// Average rating per reviewed product
print('--- 5.6 Average rating per reviewed product ---');
printjson(db.reviews.aggregate([
  { $group: { _id: '$ProductId', ReviewCount: { $sum: 1 }, AvgRating: { $avg: '$Rating' } } },
  { $lookup: { from: 'products', localField: '_id', foreignField: '_id', as: 'product' } },
  { $unwind: '$product' },
  { $project: { _id: 0, ProductName: '$product.Name', ReviewCount: 1, AvgRating: { $round: ['$AvgRating', 2] } } },
  { $sort: { AvgRating: -1 } }
]).toArray());

// 5.7 Flexible Schema — Add 5 Smartphones into products
db.products.insertMany([
  { Name: 'iPhone 16 Pro', Price: 62000, Stock: 10, Category: 'Smartphones', Brand: 'Apple', CreatedAt: new Date(), IsActive: true, BatteryCapacity: '3582 mAh', CameraResolution: '48 MP Triple', SupportedNetworks: ['4G', '5G', 'Wi-Fi 7'] },
  { Name: 'Samsung Galaxy S25 Ultra', Price: 59000, Stock: 12, Category: 'Smartphones', Brand: 'Samsung', CreatedAt: new Date(), IsActive: true, BatteryCapacity: '5000 mAh', CameraResolution: '200 MP Quad', SupportedNetworks: ['4G', '5G', 'Wi-Fi 7'] },
  { Name: 'Google Pixel 9 Pro', Price: 49000, Stock: 6, Category: 'Smartphones', Brand: 'Google', CreatedAt: new Date(), IsActive: true, BatteryCapacity: '4700 mAh', CameraResolution: '50 MP Triple', SupportedNetworks: ['4G', '5G', 'Wi-Fi 7'] },
  { Name: 'Xiaomi 14 Ultra', Price: 44000, Stock: 9, Category: 'Smartphones', Brand: 'Xiaomi', CreatedAt: new Date(), IsActive: true, BatteryCapacity: '5000 mAh', CameraResolution: '50 MP Leica Quad', SupportedNetworks: ['4G', '5G', 'Wi-Fi 7'] },
  { Name: 'OnePlus 13', Price: 39000, Stock: 14, Category: 'Smartphones', Brand: 'OnePlus', CreatedAt: new Date(), IsActive: true, BatteryCapacity: '6000 mAh', CameraResolution: '50 MP Triple', SupportedNetworks: ['4G', '5G', 'Wi-Fi 7'] }
]);
print('--- 5.7 Smartphones added:', db.products.countDocuments({ Category: 'Smartphones' }), 'Total products:', db.products.countDocuments());

// 5.8 Indexing — explain("executionStats") before vs after
print('--- 5.8 BEFORE INDEX ---');
const beforeExplain = db.products.find({ Name: 'Clean Code' }).explain('executionStats');
printjson({
  stage: beforeExplain.executionStats.executionStages.stage,
  nReturned: beforeExplain.executionStats.nReturned,
  totalDocsExamined: beforeExplain.executionStats.totalDocsExamined,
  totalKeysExamined: beforeExplain.executionStats.totalKeysExamined,
  executionTimeMillis: beforeExplain.executionStats.executionTimeMillis
});

db.products.createIndex({ Name: 1 });

print('--- 5.8 AFTER INDEX ---');
const afterExplain = db.products.find({ Name: 'Clean Code' }).explain('executionStats');
printjson({
  stage: afterExplain.executionStats.executionStages.stage,
  inputStage: afterExplain.executionStats.executionStages.inputStage ? afterExplain.executionStats.executionStages.inputStage.stage : null,
  nReturned: afterExplain.executionStats.nReturned,
  totalDocsExamined: afterExplain.executionStats.totalDocsExamined,
  totalKeysExamined: afterExplain.executionStats.totalKeysExamined,
  executionTimeMillis: afterExplain.executionStats.executionTimeMillis
});
