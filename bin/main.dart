import 'dart:convert';
import 'dart:io';

class Order {
  String item;
  String itemName;
  double price;
  String currency;
  int quantity;

  Order({
    required this.item,
    required this.itemName,
    required this.price,
    required this.currency,
    required this.quantity,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      item: json['Item'] ?? '',
      itemName: json['ItemName'] ?? '',
      // Xử lý an toàn: nếu JSON để int thì chuyển sang double
      price: (json['Price'] as num).toDouble(),
      currency: json['Currency'] ?? 'USD',
      quantity: json['Quantity'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'Item': item,
      'ItemName': itemName,
      'Price': price,
      'Currency': currency,
      'Quantity': quantity,
    };
  }

  @override
  String toString() {
    return '| ${item.padRight(8)} | ${itemName.padRight(20)} | ${price.toString().padRight(10)} | ${currency.padRight(5)} | ${quantity.toString().padRight(5)} |';
  }
}

void main() {
  String jsonInput =
      '[{"Item": "A1000","ItemName": "Iphone 15","Price": 1200,"Currency": "USD","Quantity": 1},{"Item": "A1001","ItemName": "Iphone 16","Price": 1500,"Currency": "USD","Quantity": 1}]';

  List<Order> orderList = [];


  print('--- DANH SÁCH ĐƠN HÀNG BAN ĐẦU ---');
  try {
    List<dynamic> parsedList = jsonDecode(jsonInput);
    orderList = parsedList.map((json) => Order.fromJson(json)).toList();
    displayOrders(orderList);
  } catch (e) {
    print('Lỗi khi đọc JSON: $e');
  }

  print('\n--- THÊM ĐƠN HÀNG MỚI ---');
  Order newOrder = inputOrderFromUser();
  orderList.add(newOrder);

  print('\n-> Danh sách sau khi thêm mới:');
  displayOrders(orderList);

  print('\n--- TÌM KIẾM ĐƠN HÀNG ---');
  stdout.write('Nhập tên sản phẩm cần tìm (ItemName): ');
  String? keyword = stdin.readLineSync();

  if (keyword != null && keyword.isNotEmpty) {
    List<Order> searchResults = orderList
        .where((order) =>
        order.itemName.toLowerCase().contains(keyword.toLowerCase()))
        .toList();

    if (searchResults.isEmpty) {
      print('Không tìm thấy sản phẩm nào có tên chứa "$keyword".');
    } else {
      print('-> Kết quả tìm kiếm:');
      displayOrders(searchResults);
    }
  } else {
    print('Bạn chưa nhập từ khóa tìm kiếm.');
  }

  print('\n--- LƯU FILE order.json ---');
  saveOrdersToFile(orderList, 'order.json');
}

void displayOrders(List<Order> list) {
  print('-' * 60);
  print('| ${"Mã SP".padRight(8)} | ${"Tên Sản Phẩm".padRight(20)} | ${"Giá".padRight(10)} | ${"Tiền".padRight(5)} | ${"SL".padRight(5)} |');
  print('-' * 60);
  for (var order in list) {
    print(order.toString());
  }
  print('-' * 60);
}

Order inputOrderFromUser() {
  stdout.write('Nhập mã sản phẩm (Item): ');
  String item = stdin.readLineSync() ?? '';

  stdout.write('Nhập tên sản phẩm (ItemName): ');
  String itemName = stdin.readLineSync() ?? '';

  double price = 0.0;
  while (true) {
    stdout.write('Nhập giá (Price): ');
    try {
      price = double.parse(stdin.readLineSync()!);
      break;
    } catch (e) {
      print('Lỗi: Giá phải là số. Vui lòng nhập lại.');
    }
  }

  stdout.write('Nhập đơn vị tiền tệ (Currency - VD: USD): ');
  String currency = stdin.readLineSync() ?? 'USD';

  int quantity = 0;
  while (true) {
    stdout.write('Nhập số lượng (Quantity): ');
    try {
      quantity = int.parse(stdin.readLineSync()!);
      break;
    } catch (e) {
      print('Lỗi: Số lượng phải là số nguyên. Vui lòng nhập lại.');
    }
  }

  return Order(
    item: item,
    itemName: itemName,
    price: price,
    currency: currency,
    quantity: quantity,
  );
}

void saveOrdersToFile(List<Order> list, String filename) {
  try {
    List<Map<String, dynamic>> jsonList = list.map((order) => order.toJson()).toList();

    JsonEncoder encoder = JsonEncoder.withIndent('  ');
    String jsonString = encoder.convert(jsonList);

    File file = File(filename);
    file.writeAsStringSync(jsonString);

    print('Đã lưu thành công vào file: ${file.absolute.path}');
  } catch (e) {
    print('Lỗi khi ghi file: $e');
  }
}