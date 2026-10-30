# Skenario manual PingMe

Gunakan environment staging atau demo. Jangan memakai token Telegram produksi untuk uji yang sengaja mengirim banyak pesan.

## Checklist dasar

- [ ] Buka `/` dan pastikan dashboard tampil tanpa error console.
- [ ] Buka Reminders, Calendar, History, dan Settings dari navigasi.
- [ ] Ubah light/dark mode; refresh halaman; pastikan pilihan tema tetap dan teks tetap terbaca.
- [ ] Pada lebar ponsel, buka/tutup menu; pastikan tidak ada scroll horizontal dan semua tombol mudah ditekan.
- [ ] Buka tombol lonceng; pastikan popover notifikasi tampil dan link pengaturan bekerja.

## Reminder

- [ ] Buat reminder one-time dengan judul, pesan, kategori, prioritas, dan waktu masa depan.
- [ ] Buat reminder berulang harian dan mingguan; verifikasi jadwal berikutnya.
- [ ] Edit reminder aktif; verifikasi judul, waktu, kategori, dan detail berubah setelah reload.
- [ ] Edit reminder complete; pastikan aplikasi tidak menampilkan error occurrence aktif tidak ditemukan.
- [ ] Centang reminder one-time; pastikan status menjadi complete.
- [ ] Pause/resume reminder berulang; pastikan occurrence berikutnya mengikuti status terbaru.
- [ ] Snooze reminder; pastikan waktu occurrence yang aktif bergeser 10 menit dan tidak kembali ke waktu lama setelah reload.
- [ ] Buat reminder satu kali untuk tanggal jauh, misalnya `7 Desember jam 09:00 ada rapat`; pastikan tahun terdekat dipilih.
- [ ] Buat reminder mingguan dengan `setiap Senin jam 07:00 buang sampah`; pastikan pilihan `Setiap minggu` dan konfirmasi Simpan/Batal tampil.
- [ ] Buat reminder bulanan pada tanggal 10; pastikan jadwal memakai tanggal kalender, bukan interval 30 hari.
- [ ] Buat reminder tahunan pada 17 Juni; pastikan jadwal berikutnya tetap 17 Juni tahun berikutnya.
- [ ] Hapus reminder dari dashboard dan dari Telegram; pastikan tidak muncul lagi setelah refresh.
- [ ] Gunakan aksi bulk untuk beberapa reminder, lalu batalkan dan pastikan selection bersih.

## Filter waktu dan status

- [ ] `Reminder aktif` hanya menampilkan reminder yang aktif.
- [ ] `Hari ini` menampilkan semua status pada tanggal lokal hari ini.
- [ ] `Mendatang` hanya menampilkan reminder aktif hari ini yang belum lewat.
- [ ] Periksa kasus sekitar tengah malam Asia/Jakarta agar tanggal tidak bergeser.
- [ ] Periksa reminder complete dan cancelled pada list, calendar, serta history.

## Telegram dan notifikasi

- [ ] Hubungkan Telegram menggunakan akun yang diizinkan.
- [ ] `/help`, `/start`, `/list`, `/today`, `/upcoming`, `/reminder`, `/delete`, dan `/cancel` merespons.
- [ ] Alur `/reminder` dapat dibatalkan di setiap langkah.
- [ ] Tombol inline untuk edit, hapus, pause, complete, dan snooze menunjuk ke reminder yang benar.
- [ ] Saat waktu tiba, pesan Telegram diterima satu kali.
- [ ] Setelah snooze, pesan tidak dikirim pada waktu lama dan dikirim pada waktu baru.

## Regression sebelum rilis

- [ ] `npm run lint`
- [ ] `npm run build`
- [ ] `npm run test:e2e`
- [ ] Tidak ada secret di Git status, diff, atau file yang akan di-push.
