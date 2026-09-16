# Clean up existing database records safely in reverse dependency order
puts "Clearing existing database records..."
Absensi.destroy_all
Siswa.destroy_all
Rombel.destroy_all
Rayon.destroy_all
Jurusan.destroy_all
MenuPermission.destroy_all
Menu.destroy_all
User.destroy_all

puts "Database cleared!"

# 1. Create Default Admin User
admin_email = "admin@school.sch.id"
admin_password = "password123"

admin_user = User.create!(
  email: admin_email,
  password: admin_password,
  password_confirmation: admin_password
)
puts "Admin user created: #{admin_email} (Password: #{admin_password})"

# 2. Create System Menus
default_menus = [
  { menu_name: "Dashboard", menu_route: "/", is_active: true },
  { menu_name: "Siswa", menu_route: "/siswas", is_active: true },
  { menu_name: "Presensi Siswa", menu_route: "/absensis", is_active: true },
  { menu_name: "Rombel", menu_route: "/rombels", is_active: true },
  { menu_name: "Rayon", menu_route: "/rayons", is_active: true },
  { menu_name: "Jurusan", menu_route: "/jurusans", is_active: true },
  { menu_name: "Menu", menu_route: "/menus", is_active: true },
  { menu_name: "Menu Permission", menu_route: "/menu_permissions", is_active: true }
]

created_menus = default_menus.map do |menu_attrs|
  menu = Menu.create!(
    menu_name: menu_attrs[:menu_name],
    menu_route: menu_attrs[:menu_route],
    is_active: menu_attrs[:is_active],
    created_by: admin_user.id
  )
  puts "Menu created: #{menu.menu_name} (#{menu.menu_route})"
  menu
end

# 3. Assign Full Permissions to Admin User
created_menus.each do |menu|
  MenuPermission.create!(
    user: admin_user,
    menu: menu,
    create: true,
    read: true,
    uptodate: true,
    remove: true,
    created_by: admin_user.id
  )
end
puts "Full menu permissions granted to admin user!"

# 4. Seed Academic Programs (Jurusan)
jurusans = ["PPLG (Pengembangan Perangkat Lunak)", "TJKT (Teknik Jaringan)", "DKV (Desain Komunikasi Visual)", "AKL (Akuntansi)"].map do |name|
  Jurusan.create!(jurusan: name)
end
puts "Seeded #{jurusans.size} Jurusan records."

# 5. Seed Classes (Rombel)
rombels = [
  Rombel.create!(jurusan: jurusans[0], rombel: "PPLG X-1"),
  Rombel.create!(jurusan: jurusans[0], rombel: "PPLG XI-2"),
  Rombel.create!(jurusan: jurusans[1], rombel: "TJKT X-1"),
  Rombel.create!(jurusan: jurusans[2], rombel: "DKV X-1")
]
puts "Seeded #{rombels.size} Rombel records."

# 6. Seed Regions (Rayon)
rayons = [
  Rayon.create!(rayon: "Ciawi 1"),
  Rayon.create!(rayon: "Cisarua 2"),
  Rayon.create!(rayon: "Cicurug 1"),
  Rayon.create!(rayon: "Cibedug 3")
]
puts "Seeded #{rayons.size} Rayon records."

# 7. Seed Sample Students (Siswa)
sample_siswas = [
  { nisn: "0051234561", nis: "21221001", nama: "Ahmad Rizky Pratama", jk: "Laki-laki", rombel: rombels[0], rayon: rayons[0], tempat_lahir: "Bogor", tanggal_lahir: Date.new(2007, 4, 12), alamat: "Jl. Raya Ciawi No. 45", telepon: "081234567801", nama_ortu: "Bambang Pratama", telepon_ortu: "081298765401", status: "Aktif" },
  { nisn: "0051234562", nis: "21221002", nama: "Siti Nurhaliza", jk: "Perempuan", rombel: rombels[0], rayon: rayons[1], tempat_lahir: "Jakarta", tanggal_lahir: Date.new(2007, 8, 25), alamat: "Jl. Cisarua Indah No. 12", telepon: "081234567802", nama_ortu: "Hasanuddin", telepon_ortu: "081298765402", status: "Aktif" },
  { nisn: "0051234563", nis: "21221003", nama: "Budi Santoso", jk: "Laki-laki", rombel: rombels[1], rayon: rayons[2], tempat_lahir: "Sukabumi", tanggal_lahir: Date.new(2006, 11, 5), alamat: "Jl. Veteran No. 88", telepon: "081234567803", nama_ortu: "Santoso Hadi", telepon_ortu: "081298765403", status: "Aktif" },
  { nisn: "0051234564", nis: "21221004", nama: "Dewi Anggraini", jk: "Perempuan", rombel: rombels[2], rayon: rayons[3], tempat_lahir: "Bogor", tanggal_lahir: Date.new(2007, 1, 18), alamat: "Jl. Tajur No. 23", telepon: "081234567804", nama_ortu: "Supriadi", telepon_ortu: "081298765404", status: "Aktif" },
  { nisn: "0051234565", nis: "21221005", nama: "Fajar Ramadhan", jk: "Laki-laki", rombel: rombels[3], rayon: rayons[0], tempat_lahir: "Depok", tanggal_lahir: Date.new(2007, 9, 30), alamat: "Jl. Pajajaran No. 101", telepon: "081234567805", nama_ortu: "Rahmat Hidayat", telepon_ortu: "081298765405", status: "Aktif" }
]

created_siswas = sample_siswas.map do |s_attrs|
  Siswa.create!(s_attrs)
end
puts "Seeded #{created_siswas.size} Siswa records."

# 8. Seed Attendance History (Absensi)
statuses = %w[Hadir Hadir Hadir Sakit Izin]
(0..4).each do |days_ago|
  tgl = Date.today - days_ago.days
  created_siswas.each_with_index do |siswa, idx|
    status = statuses[(idx + days_ago) % statuses.size]
    Absensi.create!(
      siswa: siswa,
      tanggal: tgl,
      status_presensi: status,
      keterangan: status == "Sakit" ? "Surat Dokter" : (status == "Izin" ? "Acara Keluarga" : nil)
    )
  end
end
puts "Seeded presensi records for past 5 days."

puts "=========================================================="
puts "DATABASE RE-SEEDED SUCCESSFULLY!"
puts "Admin Account -> Email: #{admin_email} | Password: #{admin_password}"
puts "=========================================================="
