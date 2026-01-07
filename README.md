📱 Luồng hoạt động dự án Expense Tracker
🏗️ Kiến trúc tổng quan - Clean Architecture
┌─────────────────────────────────────────────────┐
│          PRESENTATION LAYER (UI)                │
│  ┌──────────┐  ┌──────────┐  ┌──────────┐     │
│  │ Screens  │  │ Widgets  │  │ Notifiers│     │
│  └──────────┘  └──────────┘  └──────────┘     │
└────────────────────┬────────────────────────────┘
                     │ Riverpod Providers
┌────────────────────┴────────────────────────────┐
│          DOMAIN LAYER (Business Logic)          │
│  ┌──────────┐  ┌────────────────────┐          │
│  │ Entities │  │ Repository Interface│          │
│  └──────────┘  └────────────────────┘          │
└────────────────────┬────────────────────────────┘
                     │ Dependency Injection
┌────────────────────┴────────────────────────────┐
│          DATA LAYER (Implementation)            │
│  ┌──────────┐  ┌──────────┐  ┌──────────┐     │
│  │ Database │  │Repository│  │ Services │     │
│  │  (Drift) │  │   Impl   │  │   (CSV)  │     │
│  └──────────┘  └──────────┘  └──────────┘     │
└─────────────────────────────────────────────────┘

🚀 1. Luồng khởi động app
main.dart
  ↓
runApp(ProviderScope(...))
  ↓
MaterialApp → HomeScreen
  ↓
Providers Initialize:
  ├─ databaseProvider
  │    ↓
  │  AppDatabase()
  │    ↓
  │  connectToDatabase('expense_tracker')
  │    ├─ [Mobile/Desktop] → Native SQLite
  │    └─ [Web] → In-memory executor
  │
  ├─ categoryRepositoryProvider
  │    ↓
  │  DefaultCategories.seedDefaultCategories()
  │    ↓
  │  Insert 12 categories (8 expense + 4 income)
  │
  ├─ transactionRepositoryProvider
  └─ budgetRepositoryProvider

  💰 2. Luồng quản lý giao dịch (Transactions)
2.1. Xem danh sách giao dịch
HomeScreen
  ↓
ref.watch(transactionNotifierProvider)
  ↓
TransactionNotifier.loadTransactions()
  ↓
TransactionRepository.getAllTransactions()
  ↓
Drift Database: SELECT * FROM transactions ORDER BY date DESC
  ↓
Convert: TransactionData → Transaction entity
  ↓
State updates → UI rebuilds
  ↓
Display: TransactionTile with category icon/color

2.2. Thêm giao dịch mới
HomeScreen → FAB (+) button
  ↓
Navigator.push(AddTransactionScreen)
  ↓
User selects:
  ├─ Type (Income/Expense)
  ├─ Amount
  ├─ Category (filtered by type)
  ├─ Date & Time
  └─ Note (optional)
  ↓
FormValidation:
  ├─ Amount > 0
  └─ Category selected
  ↓
SaveButton pressed
  ↓
Create Transaction entity with UUID
  ↓
ref.read(transactionNotifierProvider.notifier).addTransaction()
  ↓
TransactionRepository.createTransaction()
  ↓
Drift: INSERT INTO transactions (...)
  ↓
loadTransactions() → refresh list
  ↓
Navigator.pop() → back to HomeScreen

2.3. Tính toán overview
HomeScreen → Overview Card
  ↓
ref.watch(currentMonthStatsProvider)
  ↓
TransactionRepository queries:
  ├─ getTotalIncomeByMonth(month, year)
  │    ↓
  │  SELECT SUM(amount) WHERE type='income' AND date BETWEEN...
  │
  └─ getTotalExpenseByMonth(month, year)
       ↓
     SELECT SUM(amount) WHERE type='expense' AND date BETWEEN...
  ↓
Calculate:
  ├─ Income: 5,000,000đ
  ├─ Expense: 3,500,000đ
  └─ Balance: 1,500,000đ (income - expense)
  ↓
Display with color coding


Optimizing tool selection...

📱 Luồng hoạt động dự án Expense Tracker
🏗️ Kiến trúc tổng quan - Clean Architecture
🚀 1. Luồng khởi động app
Chi tiết:

main.dart: Wrap app với ProviderScope để Riverpod hoạt động
databaseProvider: Khởi tạo database, tự động seed categories lần đầu
Platform detection: Native sử dụng SQLite file, Web dùng in-memory
💰 2. Luồng quản lý giao dịch (Transactions)
2.1. Xem danh sách giao dịch
2.2. Thêm giao dịch mới
2.3. Tính toán overview
📊 3. Luồng thống kê (Statistics)
3.1. Pie Chart - Phân bố chi tiêu
StatisticsScreen
  ↓
ref.watch(expenseBreakdownProvider(selectedDate))
  ↓
For each expense category:
  ├─ getExpenseByCategoryAndMonth(categoryId, month, year)
  │    ↓
  │  SELECT SUM(amount) WHERE categoryId=? AND type='expense' AND...
  │
  └─ Calculate percentage: (amount / totalExpense) * 100
  ↓
Sort by amount DESC
  ↓
ExpensePieChart widget
  ├─ fl_chart PieChart
  ├─ Touch interaction (highlight section)
  └─ Display percentage on chart
  ↓
Legend below:
  └─ Category icon + name + amount + percentage

Ví dụ output:
    Ăn uống:    1,200,000đ (34.3%)
    Di chuyển:    800,000đ (22.9%)
    Mua sắm:      600,000đ (17.1%)
    Giải trí:     400,000đ (11.4%)
    ...
3.2. Bar Chart - So sánh 6 tháng
StatisticsScreen
  ↓
ref.watch(monthlyComparisonProvider)
  ↓
Loop: for i = 5 to 0 (last 6 months):
  ├─ date = now.month - i
  ├─ getTotalIncomeByMonth(date.month, date.year)
  └─ getTotalExpenseByMonth(date.month, date.year)
  ↓
Create List<MonthlyComparison>
  ↓
MonthlyBarChart widget
  ├─ fl_chart BarChart
  ├─ 2 bars per month (income=green, expense=red)
  ├─ Y-axis: auto scale with padding
  └─ X-axis: T8, T9, T10, T11, T12, T1

 4. Luồng quản lý ngân sách (Budget)
4.1. Hiển thị budget progress
BudgetScreen
  ↓
ref.watch(budgetProgressProvider(selectedDate))
  ↓
Get budgets: getBudgetsByMonth(month, year)
  ↓
For each budget:
  ├─ Get spent amount:
  │    getExpenseByCategoryAndMonth(budget.categoryId, month, year)
  │
  ├─ Calculate:
  │    ├─ percentage = (spent / budget.amount) * 100
  │    ├─ remaining = budget.amount - spent
  │    └─ status:
  │         ├─ SAFE: < 70% (green)
  │         ├─ WARNING: 70-100% (orange)
  │         └─ EXCEEDED: > 100% (red)
  │
  └─ Create BudgetProgress object
  ↓
Sort by status (exceeded → warning → safe)
  ↓
Display BudgetCard:
  ├─ Category icon + name
  ├─ Status badge with color
  ├─ Progress bar (LinearProgressIndicator)
  └─ Amount details (spent / remaining / budget)

Ví dụ UI:
┌─────────────────────────────────────┐
│ 🍔 Ăn uống            🔴 85%        │
│ ━━━━━━━━━━━━━━━━━━━━░░░░           │
│ Đã chi: 1,700,000đ                  │
│ Còn lại: 300,000đ                   │
│ Ngân sách: 2,000,000đ               │
└─────────────────────────────────────┘
4.2. Thêm/sửa budget
BudgetScreen → FAB (+) button
  ↓
Navigator.push(AddBudgetScreen(date: selectedDate))
  ↓
User inputs:
  ├─ Amount (validated > 0)
  └─ Category (expense only)
  ↓
SaveButton pressed
  ↓
Create Budget entity:
  ├─ id: UUID
  ├─ categoryId
  ├─ amount
  ├─ month: selectedDate.month
  └─ year: selectedDate.year
  ↓
BudgetRepository.createBudget()
  ↓
Drift: INSERT INTO budgets (...)
  ↓
loadBudgets() → refresh
  ↓
Navigator.pop()
🔍 5. Luồng tìm kiếm & export CSV
5.1. Filter transactions
HomeScreen → Search icon
  ↓
Navigator.push(SearchScreen)
  ↓
User applies filters:
  ├─ Search text (note contains)
  ├─ Date range picker
  ├─ Type (income/expense/all)
  └─ Category selection
  ↓
_applyFiltersToList(transactions):
  ├─ Filter by search text
  ├─ Filter by date range
  ├─ Filter by type
  └─ Filter by category
  ↓
Sort by date DESC
  ↓
Display filtered list with count

5.2. Export CSV
SearchScreen → Export icon
  ↓
setState: isExporting = true
  ↓
CsvExportService.exportTransactionsToCsv(
  filteredTransactions,
  categories
)
  ↓
Build CSV data:
  ├─ Header: ['Ngày', 'Danh mục', 'Loại', 'Số tiền', 'Ghi chú']
  │
  └─ For each transaction:
       ├─ Format date: dd/MM/yyyy HH:mm
       ├─ Get category name
       ├─ Format amount: #,###
       └─ Add row to CSV
  ↓
Convert to CSV string (ListToCsvConverter)
  ↓
Get save path:
  getApplicationDocumentsDirectory() + '/transactions_yyyyMMdd_HHmmss.csv'
  ↓
Write file with UTF-8 encoding
  ↓
Show SnackBar with file path
  ↓
setState: isExporting = false

🔧 6. Platform-specific database connection
6.1. Mobile/Desktop (Native)
connectToDatabase('expense_tracker')
  ↓
[Dart conditional import: dart.library.io]
  ↓
connection/native.dart
  ↓
LazyDatabase(() async {
  ├─ getApplicationDocumentsDirectory()
  ├─ Create file path: 'dbFolder/expense_tracker.sqlite'
  └─ return NativeDatabase(file)
})
  ↓
SQLite file on disk:
  Android: /data/data/.../databases/
  iOS: Documents/
  Windows: %APPDATA%/

6.2. Web
connectToDatabase('expense_tracker')
  ↓
[Dart conditional import: dart.library.html]
  ↓
connection/web.dart
  ↓
_WebExecutor (in-memory)
  ├─ _tables: Map<String, List<Map>>
  ├─ Basic SQL parsing
  └─ CRUD operations in memory
  ↓
⚠️ Limitation: Data lost on page refresh

 7. Data flow với Riverpod
 UI Widget
  ↓ ref.watch()
Provider
  ↓ dependency
Repository
  ↓ queries
Database (Drift)
  ↓ SQL
SQLite / In-memory
  ↓ results
Entity objects
  ↓ state update
UI rebuilds automatically

🎯 Key Features Flow Summary
![alt text](image.png)