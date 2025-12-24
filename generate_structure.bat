@echo off
echo Membuat struktur folder dan file Flutter...

cd lib

REM Membuat folder utama
mkdir config
mkdir models
mkdir services
mkdir providers
mkdir screens
mkdir utils

REM Subfolder screens
mkdir screens\auth
mkdir screens\admin
mkdir screens\owner
mkdir screens\cabang

REM Membuat file di root
type NUL > main.dart
type NUL > app.dart

REM Config
type NUL > config\appwrite_client.dart
type NUL > config\app_constants.dart

REM Models
type NUL > models\user_model.dart
type NUL > models\branch_model.dart

REM Services
type NUL > services\auth_service.dart
type NUL > services\branch_service.dart

REM Providers
type NUL > providers\user_provider.dart
type NUL > providers\branch_provider.dart

REM Screens - Auth
type NUL > screens\auth\login_page.dart
type NUL > screens\auth\register_owner_page.dart

REM Screens - Admin
type NUL > screens\admin\admin_dashboard.dart

REM Screens - Owner
type NUL > screens\owner\owner_dashboard.dart
type NUL > screens\owner\branch_management.dart

REM Screens - Cabang
type NUL > screens\cabang\cabang_dashboard.dart

REM Utils
type NUL > utils\helpers.dart

echo Struktur berhasil dibuat!
pause
