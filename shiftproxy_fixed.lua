function SafeDate(fmt)
    local now = math.floor(os.time())
    local t, z = now % 86400, now // 86400 + 719468
    local era = z // 146097
    local doe = z - era * 146097
    local yoe = (doe - doe // 1460 + doe // 36524 - doe // 146096) // 365
    local doy = doe - (365 * yoe + yoe // 4 - yoe // 100)
    local mp = (5 * doy + 2) // 153
    local d, m = doy - (153 * mp + 2) // 5 + 1, mp < 10 and mp + 3 or mp - 9
    local v = { d = d, m = m, Y = yoe + era * 400 + (m <= 2 and 1 or 0), H = t // 3600, M = t % 3600 // 60, S = t % 60 }
    return (fmt:gsub("%%([dmYHMS])", function(k) return string.format(k == "Y" and "%d" or "%02d", v[k]) end))
end
local App, Arena, Bank, Panel, Social, Tracker, Ui, Util, World = {}, {}, {}, {}, {}, {}, {}, {}, {}
do
local P = [==[
Cannot start: this is not a compatible CGT environment. Missing:=Tidak bisa mulai: lingkungan CGT tidak cocok. Yang hilang:
Verifying whitelist...=Memeriksa whitelist...
Waiting for input...=Menunggu input...
Type a name or ID and press Search.=Ketik nama atau ID lalu tekan Cari.
No scan yet.=Belum ada pemindaian.
AFK - I'll be back soon.=AFK - sebentar lagi balik.
I'm back!=Gue balik!
nothing recorded here yet=belum ada catatan di sini
Server flagged chat as spam: slowing announcements to=Server menganggap chat spam: pengumuman diperlambat ke
Chat queue full: dropped a message (=Antrean chat penuh: satu pesan dibuang (
Not logged in: could not read your account ID.=Belum login: ID akun tidak terbaca.
Whitelist service unreachable.=Layanan whitelist tidak bisa dihubungi.
Access denied: this account is not on the CGT whitelist.=Akses ditolak: akun ini tidak ada di whitelist CGT.
Access not granted:=Akses tidak diberikan:
Retry verification=Coba verifikasi lagi
Authorization:=Otorisasi:
Authorized.=Terverifikasi.
for the menu,=untuk menu,
for all commands,=untuk semua perintah,
for the classic panel,=untuk panel klasik,
to stop everything.=untuk menghentikan semuanya.
Injected Shift Proxy=Shift Proxy sudah aktif
Starting=Memulai
Enter an amount of 1 or more.=Masukkan jumlah 1 atau lebih.
Donating all locks...=Mendonasikan semua lock...
No locks to donate.=Tidak ada lock untuk didonasikan.
No locks to trade.=Tidak ada lock untuk ditrade.
Item definitions are not loaded yet.=Data item belum dimuat.
No items matched=Tidak ada item yang cocok
Out of bait (ID=Umpan habis (ID
). Auto Fish stopped.=). Auto Fish berhenti.
Give a player name or a user ID.=Masukkan nama pemain atau user ID.
Auto Pull will skip=Auto Pull akan melewati
Auto Pull will pull again:=Auto Pull akan menarik lagi:
Auto Pull skipped=Auto Pull melewati
Auto Pull blacklist:=Daftar hitam Auto Pull:
A Magplant scan is already running.=Pemindaian Magplant sudah berjalan.
Not in a world.=Tidak sedang di world.
No Magplants found in this world.=Tidak ada Magplant di world ini.
Magplant scan complete.=Pemindaian Magplant selesai.
Add at least one spam message first.=Tambahkan minimal satu pesan spam dulu.
Auto-Spam is now=Auto-Spam sekarang
That is not a Discord webhook link=Itu bukan link webhook Discord
SB is not running.=SB tidak sedang berjalan.
SB is already running.=SB sudah berjalan.
SB stopped=SB dihentikan
Amount must be above 0=Jumlah harus lebih dari 0
Message is empty=Pesan kosong
SB message is empty. Type one in the menu or the SB window.=Pesan SB kosong. Isi di menu atau jendela SB.
Join a world first=Masuk world dulu
Super Broadcast started=Super Broadcast dimulai
Disconnected, SB stopped=Terputus, SB dihentikan
All SBs sent=Semua SB terkirim
Sending SB=Mengirim SB
Remaining:=Sisa:
Duration:=Durasi:
Amount:=Jumlah:
Copy Sign: waiting, wrench a sign=Salin Sign: menunggu, wrench sebuah sign
SB message=Pesan SB
Amount of SBs=Jumlah SB
World to warp to when done (optional)=World tujuan setelah selesai (opsional)
Auto reconnect + walk back=Auto sambung ulang + jalan balik
(optional)=(opsional)
is added automatically=ditambahkan otomatis
Sign text copied:=Teks sign disalin:
Enter at least one SDB line first.=Isi minimal satu baris SDB dulu.
You have no Megaphone. SDB stopped.=Kamu tidak punya Megaphone. SDB berhenti.
Super Duper Broadcast finished.=Super Duper Broadcast selesai.
tile(s). Clear it first.=tile. Hapus dulu.
That tile is already in=Tile itu sudah ada di
tiles cleared.=tile dihapus.
You are not in a world.=Kamu tidak sedang di world.
Chandelier manager is already running.=Pengatur chandelier sudah berjalan.
Select at least one break tile first.=Pilih minimal satu tile break dulu.
no chandeliers left in your inventory.=chandelier di inventory habis.
No chandeliers left in your inventory. Auto host paused.=Chandelier di inventory habis. Auto host dijeda.
placements used on every tile=jatah pasang sudah dipakai di semua tile
could not place at (%d,%d). Check range and backpack chandeliers.=gagal pasang di (%d,%d). Cek jarak dan chandelier di backpack.
World changed, auto host stopped.=World berubah, auto host dihentikan.
A BTK step failed, check the log.=Satu langkah BTK gagal, cek log.
yet. Use /btksetup.=. Gunakan /btksetup.
stand on your HOST CENTER tile, then punch ANY block=berdiri di tile TENGAH HOST, lalu pukul blok APA SAJA
punch the P1 BET tiles (max 1)=pukul tile BET P1 (maks 1)
punch the P2 BET tiles (max 1)=pukul tile BET P2 (maks 1)
punch the P1 BREAK tile(s)=pukul tile BREAK P1
punch the P2 BREAK tile(s)=pukul tile BREAK P2
punch the TAX tiles (max 3)=pukul tile TAX (maks 3)
punch P1 PULL SPOT (for Full Auto)=pukul TITIK TARIK P1 (untuk Full Auto)
punch P2 PULL SPOT (for Full Auto)=pukul TITIK TARIK P2 (untuk Full Auto)
layout ready=layout siap
layout incomplete=layout belum lengkap
Done with this step? Type=Selesai dengan langkah ini? Ketik
(or press Next). Cancel with=(atau tekan Lanjut). Batalkan dengan
Not needed? Type=Tidak perlu? Ketik
to skip.=untuk melewati.
Setup is already running. Use /btknext or /btkcancel.=Setup sudah berjalan. Gunakan /btknext atau /btkcancel.
Stop the auto host / wait for the running action first.=Hentikan auto host / tunggu aksi yang berjalan dulu.
Guided setup for=Setup terpandu untuk
. Punches only select tiles, nothing breaks.=. Pukulan hanya memilih tile, tidak ada yang hancur.
Setup done for=Setup selesai untuk
. Ready to host.=. Siap host.
. Still incomplete.=. Masih belum lengkap.
No setup running. Press Guided setup first.=Tidak ada setup. Tekan Setup Terpandu dulu.
This step needs at least one tile:=Langkah ini butuh minimal satu tile:
No setup is running.=Tidak ada setup yang berjalan.
Setup cancelled, old layout restored=Setup dibatalkan, layout lama dikembalikan
Host center set to=Tengah host diatur ke
Gems collected off break tiles:=Gems diambil dari tile break:
drop did not go through.=drop tidak berhasil.
A drop is already running.=Drop lain sedang berjalan.
Not enough locks: you need=Lock kurang: kamu butuh
: another round action is still running.=: aksi ronde lain masih berjalan.
A round is already running. Drop the prize first (or /btkreset).=Ronde sedang berjalan. Drop hadiah dulu (atau /btkreset).
Set the bet tiles for both players first.=Atur tile bet kedua pemain dulu.
Set the bet tiles first.=Atur tile bet dulu.
Waiting for both bets.=Menunggu kedua bet.
Bets are not equal.=Bet tidak sama.
Could not pick up everything (=Tidak semua terambil (
left). Move closer and take again.=tersisa). Mendekat lalu ambil lagi.
reached your backpack. Check it before dropping.=masuk backpack. Cek dulu sebelum drop.
Bets collected:=Bet terkumpul:
Wait for the running action to finish first.=Tunggu aksi yang berjalan selesai dulu.
Check the gems first.=Cek gems dulu.
Take the bets first, no round is running.=Ambil bet dulu, belum ada ronde.
Take the bets first.=Ambil bet dulu.
Draw. Returning the bets=Seri. Bet dikembalikan
Bets returned (draw):=Bet dikembalikan (seri):
Not every bet went back (P1 owed=Belum semua bet kembali (P1 kurang
). Press drop again.=). Tekan drop lagi.
wins. Dropped=menang. Di-drop
Prize dropped:=Hadiah di-drop:
went out. Press drop again for the rest.=keluar. Tekan drop lagi untuk sisanya.
No tax tiles set, kept tax.=Tile tax belum diatur, tax disimpan.
Tax tiles had no room for=Tile tax tidak muat untuk
, kept it.=, disimpan.
. Drop your bet=. Taruh bet kamu
Refund could not pick up the whole bet (=Refund gagal mengambil semua bet (
). Auto host paused, return it by hand.=). Auto host dijeda, kembalikan manual.
was returned. Pay the rest by hand.=dikembalikan. Bayar sisanya manual.
The refund drop failed. Return=Drop refund gagal. Kembalikan
by hand.=secara manual.
Auto host is already running.=Auto host sudah berjalan.
A round is still open. Finish it with Drop prize or Reset round.=Ronde masih terbuka. Selesaikan dengan Drop hadiah atau Reset ronde.
Set the host center tile first.=Atur tile tengah host dulu.
Set break tiles for both players first.=Atur tile break kedua pemain dulu.
Set the P1/P2 pull spots first=Atur titik tarik P1/P2 dulu
Full Auto Host started (pulls players)=Full Auto Host dimulai (menarik pemain)
Auto Host started (no pulling)=Auto Host dimulai (tanpa tarik)
Auto Host started: get players onto the bet tiles yourself=Auto Host dimulai: arahkan pemain ke tile bet sendiri
Full Auto Host started=Full Auto Host dimulai
Auto host stopped:=Auto host dihentikan:
Auto host stopped=Auto host dihentikan
manual stop=dihentikan manual
(TIE BREAKER)=(PENENTUAN)
(LAST ROUND)=(RONDE TERAKHIR)
Missing break tile for P=Tile break belum ada untuk P
A chandelier was not seen on its tile. Auto host paused, check it.=Chandelier tidak terlihat di tile. Auto host dijeda, cek dulu.
A chandelier was not seen on its tile. Auto host paused.=Chandelier tidak terlihat di tile. Auto host dijeda.
: break now (3 chandeliers each)=: break sekarang (3 chandelier masing-masing)
: break now=: break sekarang
Break timed out. Auto host paused, finish the round by hand.=Waktu break habis. Auto host dijeda, selesaikan ronde manual.
Both get 1 extra chandelier (closest to 21 wins)=Keduanya dapat 1 chandelier tambahan (paling dekat 21 menang)
Placing 1 extra chandelier each (higher wins)=Pasang 1 chandelier tambahan masing-masing (tertinggi menang)
1 more chandelier each=1 chandelier lagi masing-masing
AUTO WINS!=OTOMATIS MENANG!
(21 AUTO WIN!)=(21 LANGSUNG MENANG!)
(CLOSEST TO 21)=(PALING DEKAT 21)
closest to 21=paling dekat 21
say STOP (S) or GO (G) -=ketik STOP (S) atau GO (G) -
say STOP or GO=ketik STOP atau GO
STOP or GO?=STOP atau GO?
has to break=harus break
left the world, counted as STOP=keluar world, dianggap STOP
Get on the bet tiles to play=Naik ke tile bet untuk main
to play=untuk main
seat freed (=kursi dikosongkan (
) - left or never bet=) - keluar atau tidak bet
is free again. Type=kosong lagi. Ketik
says GO! 1 more chandelier for both players...=bilang GO! 1 chandelier lagi untuk kedua pemain...
STOPS on=STOP di
: the chandelier broke but no gems came out=: chandelier pecah tapi tidak keluar gems
Gems out:=Gems keluar:
The drop did not finish. Auto host paused, check your backpack.=Drop tidak selesai. Auto host dijeda, cek backpack.
TIE BREAKER=PENENTUAN
Not enough chandeliers in your inventory.=Chandelier di inventory kurang.
chandelier did not place. Press Chandeliers again.=chandelier tidak terpasang. Tekan Chandelier lagi.
Auto host is running.=Auto host sedang berjalan.
We have a winner, drop the prize.=Sudah ada pemenang, drop hadiahnya.
Check the gems for this round first.=Cek gems ronde ini dulu.
Switch to BJ mode first (/btk).=Pindah ke mode BJ dulu (/btk).
Auto Host is not currently asking anyone to stop or go.=Auto Host belum menanya siapa pun untuk stop atau lanjut.
Nobody is being asked to stop or go.=Tidak ada yang ditanya stop atau lanjut.
Drop the prize=Drop hadiah
(Player can type stop/go, or use /bjstop /bjgo)=(Pemain bisa ketik stop/go, atau pakai /bjstop /bjgo)
Already checked, drop the prize.=Sudah dicek, drop hadiahnya.
Press Chandeliers first.=Tekan Chandelier dulu.
has not broken yet.=belum break.
Broken. Waiting a moment for gems, will count automatically...=Sudah pecah. Tunggu gems sebentar, dihitung otomatis...
Gems counted:=Gems dihitung:
Wait for the running host action to finish first.=Tunggu aksi host yang berjalan selesai dulu.
Nothing to convert.=Tidak ada yang bisa dikonversi.
No telephone nearby to convert DL.=Tidak ada telepon dekat untuk konversi DL.
You have no Blue Gem Locks to deposit.=Kamu tidak punya Blue Gem Lock untuk deposit.
You only have=Kamu cuma punya
The bank did not respond. Is that more than the bank holds?=Bank tidak merespons. Mungkin melebihi isi bank?
The bank did not respond.=Bank tidak merespons.
Your bank is empty.=Bank kamu kosong.
No locks in your backpack.=Tidak ada lock di backpack.
Switch game mode (BTK / BJ).=Ganti mode game (BTK / BJ).
Take bets and calculate tax.=Ambil bet dan hitung tax.
Check gems and announce the winner.=Cek gems dan umumkan pemenang.
Drop prize and tax, reset the round.=Drop hadiah dan tax, reset ronde.
Guided setup: punch tiles (saved per world).=Setup terpandu: pukul tile (disimpan per world).
Cancel guided setup and keep old layout.=Batalkan setup dan pakai layout lama.
Forget the current round (nothing is dropped).=Lupakan ronde ini (tidak ada yang di-drop).
Seats cleared=Kursi dikosongkan
Buy Chandeliers: nothing was bought. Check locks/stock.=Beli Chandelier: tidak ada yang terbeli. Cek lock/stok.
Buy Chandeliers cancelled.=Beli Chandelier dibatalkan.
Toggle Auto Fish.=Nyalakan/matikan Auto Fish.
Open the Shift Proxy menu.=Buka menu Shift Proxy.
Show the command list in a menu.=Tampilkan daftar perintah di menu.
Show all BTK / BJ commands.=Tampilkan semua perintah BTK / BJ.
Look up an item in the database.=Cari item di database.
Show your lock and gem totals.=Tampilkan total lock dan gems.
Never auto-pull this player.=Jangan pernah auto-pull pemain ini.
Wrench a player to see their balance=Wrench pemain untuk lihat saldonya
Only auto-pull players holding at least this much.=Hanya tarik pemain dengan saldo minimal segini.
Telephone found at=Telepon ditemukan di
Stop all Shift Proxy features and remove its hooks.=Hentikan semua fitur Shift Proxy.
Unknown command /=Perintah tidak dikenal /
Unknown command:=Perintah tidak dikenal:
Network use: whitelist, cloud settings, translate and your webhooks.=Jaringan dipakai untuk: whitelist, cloud, terjemahan dan webhook kamu.
. Type /shifthelp for the list.=. Ketik /shifthelp untuk daftar.
failed, see the Logs page.=gagal, lihat halaman Log.
: enter a number.=: masukkan angka.
QUICK TOGGLES=TOMBOL CEPAT
Proxy Menu=Menu Proxy
Stop everything=Hentikan semua
Show my balance=Lihat saldo saya
Open ImGui panel=Buka panel ImGui
MOVEMENT & VIEW=GERAK & TAMPILAN
Faster movement (x2)=Gerak lebih cepat (x2)
Mod Zoom (re-enter world)=Mod Zoom (masuk ulang world)
Click a tile to take its locks (and Display Box items)=Klik tile untuk ambil lock (dan item Display Box)
Hop next to far Display Boxes=Lompat ke Display Box yang jauh
Announce gems when you punch a tile=Umumkan gems saat pukul tile
Gem numbers on tiles=Angka gems di tile
Fast drop (no confirmation)=Drop cepat (tanpa konfirmasi)
Fast trash (no confirmation)=Trash cepat (tanpa konfirmasi)
Tap a far tile to travel there=Ketuk tile jauh untuk pergi ke sana
Require a double tap=Perlu ketuk dua kali
Stop moving=Berhenti bergerak
Fly to X, Y=Terbang ke X, Y
Enter X and Y first.=Isi X dan Y dulu.
Fly to player=Terbang ke pemain
WAYPOINTS (this world)=TITIK SIMPAN (world ini)
Name for a new waypoint=Nama titik baru
Save my tile as waypoint=Simpan tile saya sebagai titik
No waypoints saved in this world yet.=Belum ada titik tersimpan di world ini.
WRENCH MODE (pick one)=MODE WRENCH (pilih satu)
CHAT LINES (use {GrowID} for the name)=BARIS CHAT (pakai {GrowID} untuk nama)
AUTO BUY (pick one)=BELI OTOMATIS (pilih satu)
Pull if the balance can't be read=Tarik jika saldo tidak terbaca
where I stand=posisi saya
Clear all pull tiles=Hapus semua tile tarik
Value or name=Nilai atau nama
No spins recorded yet.=Belum ada spin tercatat.
No spam messages yet.=Belum ada pesan spam.
No messages yet.=Belum ada pesan.
Start SB with the message above=Mulai SB dengan pesan di atas
Copy a wrenched sign into the message=Salin sign yang di-wrench ke pesan
Gem pop (chat/bubble)=Gems muncul (chat/gelembung)
Switch BTK / BJ=Ganti BTK / BJ
Chandeliers / Next=Chandelier / Lanjut
BJ: GO (break)=BJ: GO (break)
BJ: STOP (stand)=BJ: STOP (stand)
Drop prize & reset=Drop hadiah & reset
GUIDED SETUP (punch tiles)=SETUP TERPANDU (pukul tile)
Set host center=Atur tengah host
Set P1 pull spot=Atur titik tarik P1
Set P2 pull spot=Atur titik tarik P2
Tax percent (0-50)=Persen tax (0-50)
Tax drop share (0-100)=Bagian tax di-drop (0-100)
Translate what I type=Terjemahkan yang saya ketik
Translate what others say=Terjemahkan chat orang lain
Gemini API key (for AI)=API key Gemini (untuk AI)
Pull last player again=Tarik pemain terakhir lagi
Pull everyone=Tarik semua orang
Stop pulling=Berhenti menarik
Count floor drops=Hitung drop di lantai
Show the original text too=Tampilkan juga teks asli
Stand, face the empty spot, then start.=Berdiri, hadap tempat kosong, lalu mulai.
AUTO TRASH (cannot be undone)=AUTO TRASH (tidak bisa dibatalkan)
AUTO BUY (spends your gems)=BELI OTOMATIS (memakai gems)
Expression (+ - * / % and brackets)=Ekspresi (+ - * / % dan kurung)
CHAT STYLE (applies to what you type)=GAYA CHAT (untuk yang kamu ketik)
DROPS & COLLECTION=DROP & KOLEKSI
Run a command (e.g. /path 10 20)=Jalankan perintah (mis. /path 10 20)
Type a command first, for example /path 10 20.=Ketik perintah dulu, contoh /path 10 20.
Reset every setting to default=Kembalikan semua pengaturan ke awal
This page failed to load, see Logs.=Halaman gagal dimuat, lihat Log.
Settings last for this run only: the CGT API has no file storage.=Pengaturan hanya untuk sesi ini: API CGT tidak punya penyimpanan file.
Unlimited unzoom (re-enter world after toggling).=Unzoom tanpa batas (masuk ulang world setelah diubah).
No waypoints here. Use /wp set <name>.=Tidak ada titik di sini. Pakai /wp set <nama>.
the target tile is blocked.=tile tujuan terhalang.
the way is blocked.=jalan terhalang.
the server keeps correcting your position.=server terus mengoreksi posisimu.
Panic button: stop pathfinding, fishing, spam, broadcasts, surgery, scans and auto host.=Tombol darurat: hentikan semua aktivitas otomatis.
Enter a block ID you are holding.=Masukkan ID blok yang kamu punya.
Out of blocks.=Blok habis.
No trees found.=Tidak ada pohon.
Harvest pass finished.=Panen selesai.
Farm stopped: out of seeds.=Farm berhenti: seed habis.
Turn off Anti-Pickup first.=Matikan Anti-Pickup dulu.
Translation failed, sent your original text.=Terjemahan gagal, teks asli dikirim.
Auto buff stopped: item ran out.=Auto buff berhenti: item habis.
You do not have that seed.=Kamu tidak punya seed itu.
Nothing on the floor.=Tidak ada apa-apa di lantai.
Nothing was running.=Tidak ada yang berjalan.
What would you like to display=Mau pajang apa
Seed ID (from inventory or remote)=ID Seed (dari inventory atau remote)
Grow time (seconds)=Waktu tumbuh (detik)
Use Ultra World Spray (skip waiting)=Pakai Ultra World Spray (tanpa menunggu)
Use Magplant Remote=Pakai Remote Magplant
Loop forever=Ulang terus
Start PTHT (plant + harvest)=Mulai PTHT (tanam + panen)
Plant only=Tanam saja
Harvest only=Panen saja
Stop PTHT=Stop PTHT
Hold the Magplant Remote or enter a seed ID you own.=Pegang Remote Magplant atau masukkan ID seed yang kamu punya.
PTHT stopped=PTHT berhenti
PTHT started=PTHT dimulai
PTHT finished=PTHT selesai
Planting=Menanam
Harvesting=Memanen
Waiting for trees=Menunggu pohon tumbuh
Out of seeds or remote is empty=Seed habis atau remote kosong
Spraying=Menyemprot
(BJ alias)=(alias BJ)
Add your tile to Break P1 (1 or 3 tiles).=Tambah tile kamu ke Break P1 (1 atau 3 tile).
Add your tile to Break P2 (1 or 3 tiles).=Tambah tile kamu ke Break P2 (1 atau 3 tile).
commands available=perintah tersedia
A FEW TO TRY=COBA INI
ANTI-DISCONNECT=ANTI PUTUS
AUTO FISH=AUTO MANCING
AUTO TRANSLATE=AUTO TERJEMAH
AUTO-SPAM=AUTO SPAM
AUTOMATION=OTOMATISASI
CALCULATOR=KALKULATOR
CASINO SPINS=SPIN KASINO
COMMANDS=PERINTAH
CONVERSION=KONVERSI
CONVERT=KONVERSI
DISPLAY BOXES & GEMS=DISPLAY BOX & GEMS
DISPLAY=TAMPILAN
DONATION BOX=KOTAK DONASI
ERRORS=GALAT
FARMING=BERTANI
FILTERS=SARINGAN
HOSTING=JADI HOST
GO TO=PERGI KE
ITEM DATABASE=DATABASE ITEM
LATEST SPINS=SPIN TERBARU
LEWA MULTIPLIER=PENGALI LEWA
Lewa multiplier=Pengali Lewa
MANAGE=KELOLA
MODULES=MODUL
OPTIONS=OPSI
OTHER LOGS=LOG LAIN
OTHER=LAINNYA
PLAYERS=PEMAIN
PULL TILES=TILE TARIK
PUNCH AND BUILD=PUKUL DAN PASANG
RULES=ATURAN
RUN OR SEARCH=JALANKAN ATAU CARI
SESSION=SESI
SHORTCUTS=PINTASAN
SPEED AND RANGE=KECEPATAN DAN JARAK
SPIN READER=PEMBACA SPIN
STORAGE=PENYIMPANAN
SUPER DUPER BROADCAST=SUPER DUPER BROADCAST
SURGERY=OPERASI
TRADE WINDOW=JENDELA TRADE
TRANSLATE=TERJEMAH
WALLET=DOMPET
tidak ada yet=belum ada
AFK message=Pesan AFK
AI writing style=Gaya tulis AI
AI model=Model AI
Access:=Akses:
Authorized=Terverifikasi
All readers at once (default)=Semua pembaca sekaligus (bawaan)
All worlds=Semua world
Take everything out=Ambil semuanya
Anti-DC always on=Anti-DC selalu aktif
(cancel pickup packets)=(batalkan paket pickup)
Auto collect drops=Auto ambil drop
Auto combine 100 locks upward=Auto gabung 100 lock ke atas
Auto geiger=Auto geiger
Auto rejoin world=Auto masuk ulang world
AUTO HOST (no pulling)=AUTO HOST (tanpa tarik)
FULL AUTO HOST (pulls players)=FULL AUTO HOST (tarik pemain)
BTK command list=Daftar perintah BTK
Full command list=Daftar semua perintah
Back message=Pesan kembali
Ban line=Kalimat ban
Pull line=Kalimat tarik
Kick line=Kalimat tendang
New message=Pesan baru
Batch size=Ukuran batch
Cast direction:=Arah lempar:
Console message filter (Hide Spammer / Block SB)=Saringan pesan konsol (Sembunyikan Spammer / Blok SB)
Convert locks now=Konversi lock sekarang
Custom name=Nama custom
Use custom name=Pakai nama custom
Restore my name=Kembalikan nama saya
(0 kinds)=(0 jenis)
(wrench a box to set it)=(wrench kotak untuk mengatur)
Start (uses the panel's message)=Mulai (pakai pesan panel)
Start (reset count)=Mulai (reset hitungan)
Reset counter=Reset hitungan
if none=jika belum punya
Start and buy a counter=Mulai dan beli counter
Harvest my row=Panen baris saya
Plant my row=Tanam baris saya
Indexed sprite rendering=Render sprite terindeks
Item IDs, comma separated=ID item, dipisah koma
Item ID to drop=ID item untuk di-drop
Amount to keep=Jumlah yang disimpan
Run it=Jalankan
Join word=Kata gabung
My language=Bahasa saya
Their language=Bahasa mereka
Name color code=Kode warna nama
No locks collected yet.=Belum ada lock diambil.
Normal speed=Kecepatan normal
panel visible=panel terlihat
Re-check banner/logo files=Cek ulang file banner/logo
not installed=belum terpasang
Recent events=Kejadian terbaru
Recent Events=Kejadian Terbaru
Rejoin this world=Masuk ulang world ini
Show panel on start=Tampilkan panel saat mulai
Show the blacklist=Tampilkan daftar hitam
Short spin layout=Susunan spin pendek
value then spin=nilai lalu spin
spin then value=spin lalu nilai
Long spin=Spin panjang
Short spin=Spin pendek
Hide keywords (comma separated)=Kata kunci disembunyikan (dipisah koma)
This world:=World ini:
Worlds this session=World sesi ini
This World=World Ini
Tile Prediction=Prediksi Tile
Tiles to plant=Jumlah tile ditanam
Trade target:=Target trade:
Work out tax=Hitung tax
Tax amount=Jumlah tax
Tax percent=Persen tax
Text colour:=Warna teks:
Unload Shift Proxy=Matikan Shift Proxy
Metode: movement packet=Metode: paket gerak
movement packet=paket gerak
walk a step=jalan selangkah
collect range=jarak ambil
Collect range (tiles)=Jarak ambil (tile)
Skin:=Warna kulit:
No CGT=Tidak ada di CGT
WARNING=PERINGATAN
Auto surgery (wrench the patient)=Auto operasi (wrench pasien)
Body Wrench (touch a player)=Body Wrench (sentuh pemain)
Donate mode=Mode donasi
Clear the trade=Kosongkan trade
Clear stats=Hapus statistik
Clear everything=Hapus semuanya
Remove last message=Hapus pesan terakhir
Last spam message removed.=Pesan spam terakhir dihapus.
Spam message #=Pesan spam #
Move faster (multiplies your acceleration). /speed alone toggles x2.=Bergerak lebih cepat. /speed saja mengganti x2.
Set the first free Auto Pull slot to your tile.=Isi slot Auto Pull kosong dengan tile kamu.
Clear all Auto Pull slots.=Hapus semua slot Auto Pull.
Change skin color.=Ganti warna kulit.
Select the casino spin reader mode.=Pilih mode pembaca spin kasino.
Open the Logs menu: drops and collection ledger, recent events, worlds and system logs.=Buka menu Log: catatan drop dan koleksi, kejadian, world dan log sistem.
Show spin counters and the last 10 spin numbers.=Tampilkan hitungan spin dan 10 angka terakhir.
Show or set the delay between announcements=Lihat atau atur jeda antar pengumuman
Edit an Auto-Spam message.=Ubah pesan Auto-Spam.
Toggle anti-disconnect (keeps you from idling out).=Ganti anti putus koneksi.
Print where you are and which features are running.=Tampilkan posisi dan fitur yang berjalan.
Toggle click Display Box to take item (no teleport).=Ganti klik Display Box untuk ambil item (tanpa teleport).
Toggle live on-screen tile (x, y) readout.=Ganti info tile (x, y) di layar.
Toggle chat/bubble gem pop on BTK break tiles.=Ganti gems muncul di tile break BTK.
Toggle on-tile gem count overlay (item ID 112).=Ganti angka gems di atas tile.
Deposit Blue Gem Locks into the bank (all = everything).=Setor Blue Gem Lock ke bank (all = semua).
Withdraw Blue Gem Locks from the bank (all = everything).=Tarik Blue Gem Lock dari bank (all = semua).
Drop all locks in your backpack.=Drop semua lock di backpack.
Wrench mode: Pull.=Mode wrench: Tarik.
Wrench mode: Kick.=Mode wrench: Tendang.
Toggle Body Wrench (touch a player's body with the Wrench selected).=Ganti Body Wrench (sentuh badan pemain).
Toggle Auto CV (convert 100 WL/DL/BGL right after collecting them).=Ganti Auto CV (konversi 100 WL/DL/BGL setelah diambil).
Set the FlyPath speed (px/s).=Atur kecepatan terbang (px/s).
Toggle tap-to-pathfind (tap any far tile to travel there).=Ganti ketuk-untuk-jalan.
Stop active pathfinding.=Hentikan pencarian jalan.
Pathfind to a tile, a saved waypoint or a player.=Pergi ke tile, titik simpan, atau pemain.
Save/load your settings on the Discord bot server.=Simpan/muat pengaturan di server bot Discord.
Switch the whole proxy between Indonesian and English.=Ganti seluruh proxy antara Indonesia dan Inggris.
PTHT: plant, wait or spray, then harvest.=PTHT: tanam, tunggu atau semprot, lalu panen.
Punch and build on the tile you face.=Pukul dan pasang di tile depan kamu.
Translate chat. /trans id sets their language.=Terjemahkan chat. /trans id mengatur bahasa mereka.
]==]
local W = [==[
the= a= an= is= are= was= be= of= to=ke and=dan or=atau not=tidak no=tidak on=aktif off=mati ON=AKTIF OFF=MATI in=di at=di for=untuk from=dari with=dengan without=tanpa your=kamu you=kamu my=saya me=saya it=itu its= this=ini that=itu all=semua ALL=SEMUA first=dulu again=lagi now=sekarang more=lagi next=berikutnya back=kembali home=beranda
Enabled=Diaktifkan Disabled=Dimatikan enabled=aktif disabled=nonaktif start=mulai Start=Mulai started=dimulai stop=berhenti Stopped=Berhenti stopped=berhenti cancel=batal Cancel=Batal Close=Tutup Apply=Terapkan Refresh=Segarkan Save=Simpan save=simpan saved=tersimpan Load=Muat load=muat loaded=dimuat Reset=Reset Clear=Hapus clear=hapus cleared=dihapus Remove=Hapus remove=hapus removed=dihapus Delete=Hapus Add=Tambah add=tambah added=ditambahkan Edit=Ubah Set=Atur set=atur Toggle=Ganti toggle=ganti Open=Buka open=buka Show=Tampilkan show=tampilkan Hide=Sembunyikan hide=sembunyikan Print=Cetak Run=Jalankan run=jalankan Search=Cari search=cari Find=Cari Check=Cek check=cek Count=Hitung Counts=Menghitung Select=Pilih Choose=Pilih pick=pilih Pick=Pilih Enter=Masukkan enter=masukkan Type=Ketik type=ketik typed=diketik Press=Tekan press=tekan Use=Gunakan use=gunakan Using=Memakai Usage=Cara pakai Wait=Tunggu wait=tunggu Waiting=Menunggu waiting=menunggu Running=Berjalan running=berjalan finished=selesai done=selesai Done=Selesai failed=gagal Failed=Gagal Error=Galat Errors=Galat error=galat Unknown=Tidak dikenal unknown=tidak dikenal
Drop=Drop Dropped=Di-drop dropped=di-drop Collect=Kumpulkan Collected=Diambil collected=diambil Collection=Koleksi Take=Ambil take=ambil Buy=Beli buy=beli buying=membeli Sell=Jual Bet=Bet Bets=Bet Prize=Hadiah prize=hadiah Winner=Pemenang winner=pemenang wins=menang win=menang WIN=MENANG Draw=Seri draw=seri DRAW=SERI Round=Ronde round=ronde Player=Pemain player=pemain Players=Pemain players=pemain name=nama Name=Nama names=nama amount=jumlah Amount=Jumlah total=total Total=Total message=pesan messages=pesan Message=Pesan value=nilai Balance=Saldo balance=saldo Wallet=Dompet Bank=Bank Deposit=Setor Withdraw=Tarik Donate=Donasi donate=donasi Donation=Donasi Trade=Trade Box=Kotak box=kotak
Pull=Tarik pull=tarik pulled=ditarik Kick=Tendang Ban=Ban blacklist=daftar hitam Blacklist=Daftar hitam Blacklisted=Masuk daftar hitam Settings=Pengaturan settings=pengaturan Setting=Pengaturan setting=pengaturan Info=Info About=Tentang General=Umum Commands=Perintah commands=perintah command=perintah Command=Perintah list=daftar List=Daftar Menu=Menu Page=Halaman page=halaman panel=panel Panel=Panel window=jendela Window=Jendela Section=Bagian Welcome=Selamat datang Version=Versi Edition=Edisi Access=Akses Uptime=Waktu aktif Active=Aktif active=aktif Status=Status status=status State=Keadaan Action=Aksi action=aksi Method=Metode Interval=Jeda Delay=Jeda delay=jeda seconds=detik minutes=menit Every=Setiap every=setiap after=setelah before=sebelum when=saat When=Saat while=selama until=sampai if=jika If=Jika only=hanya Only=Hanya also=juga Also=Juga
World=World world=world Worlds=World Tile=Tile tile=tile tiles=tile block=blok Block=Blok blocks=blok Item=Item item=item items=item Items=Item Inventory=Inventory inventory=inventory backpack=backpack floor=lantai seed=seed Seed=Seed trees=pohon tree=pohon Harvest=Panen harvest=panen Plant=Tanam plant=tanam planted=ditanam placed=dipasang place=pasang Placing=Memasang punch=pukul Punch=Pukul break=break build=pasang grow=tumbuh empty=kosong Empty=Kosong full=penuh missing=hilang Missing=Kurang found=ditemukan selected=dipilih ready=siap Ready=Siap
Fish=Mancing fish=ikan Casts=Lemparan Caught=Tertangkap Catches=Tangkapan Bait=Umpan Speed=Kecepatan speed=kecepatan Fly=Terbang fly=terbang Flying=Terbang Walk=Jalan walk=jalan Move=Gerak move=gerak Movement=Gerakan Teleport=Teleport Arrived=Sampai Pathfinding=Mencari jalan path=jalur Skin=Kulit skin=kulit Color=Warna color=warna colour=warna Text=Teks text=teks Chat=Chat chat=chat Spam=Spam Broadcast=Broadcast Logs=Log logs=log Log=Log Recent=Terbaru recent=terbaru Latest=Terbaru Events=Kejadian events=kejadian System=Sistem system=sistem History=Riwayat history=riwayat Ledger=Buku catatan ledger=catatan Session=Sesi session=sesi Result=Hasil result=hasil Calculator=Kalkulator Calculate=Hitung Calc=Hitung Expression=Ekspresi Translate=Terjemahkan translation=terjemahan language=bahasa Language=Bahasa style=gaya Automation=Otomatisasi Tools=Alat Extras=Tambahan Surgery=Operasi surgery=operasi patient=pasien Scan=Pindai scan=pindai Scanning=Memindai Scanned=Dipindai Progress=Progres progress=progres stock=stok Stock=Stok report=laporan Privacy=Privasi network=jaringan request=permintaan server=server account=akun cloud=cloud Cloud=Cloud connect=sambung Reconnecting=Menyambung ulang Reconnected=Tersambung lagi Lost=Kehilangan connection=koneksi Disconnected=Terputus
Nothing=Tidak ada nothing=tidak ada None=Kosong none=tidak ada Not=Tidak enough=cukup need=butuh have=punya has=punya do=lakukan did=telah could=bisa cannot=tidak bisa Cannot=Tidak bisa can't=tidak bisa left=sisa Left=Kiri Right=Kanan right=kanan here=di sini there=di sana near=dekat nearby=dekat far=jauh away=jauh own=sendiri yourself=sendiri one=satu both=kedua each=masing-masing same=sama other=lain Other=Lain new=baru New=Baru old=lama last=terakhir Last=Terakhir first=dulu Your=Kamu their=mereka them=mereka they=mereka what=apa which=yang who=siapa where=tempat how=cara How=Cara many=banyak times=kali off.=mati
]==]
local phrases, words, cache, n = {}, {}, {}, 0
for line in P:gmatch("[^\n]+") do
    local at = line:find("=", 1, true)
    if at then phrases[#phrases + 1] = { line:sub(1, at - 1), line:sub(at + 1) } end
end
table.sort(phrases, function(a, b) return #a[1] > #b[1] end)
for k, v in W:gmatch("([%a'%.]+)=([^=\n]-)%f[%z\n ]") do words[k] = v end
for line in W:gmatch("[^\n]+") do
    local key, val
    for tok in line:gmatch("%S+") do
        local k, v = tok:match("^([%a'%.]+)=(.*)$")
        if k then
            if key then words[key] = val end
            key, val = k, v
        elseif key then val = val .. " " .. tok end
    end
    if key then words[key] = val end
end
local function segment(s)
    local hold = {}
    for _, p in ipairs(phrases) do
        local en, from = p[1], 1
        while true do
            local a, b = s:find(en, from, true)
            if not a then break end
            local cutL = en:match("^%a") and a > 1 and s:sub(a - 1, a - 1):match("[%a/]")
            local cutR = en:match("%a$") and s:sub(b + 1, b + 1):match("%a")
            if cutL or cutR then from = a + 1
            else
                hold[#hold + 1] = p[2]
                local mark = "\1" .. #hold .. "\1"
                s = s:sub(1, a - 1) .. mark .. s:sub(b + 1)
                from = a + #mark
            end
        end
    end
    s = s:gsub("()([%a']+)()", function(a, w, b)
        local prev, nxt = s:sub(a - 1, a - 1), s:sub(b, b)
        if a > 1 and prev:match("[/_%d%.]") then return nil end
        if nxt:match("[_%d]") then return nil end
        return words[w]
    end)
    return (s:gsub("\1(%d+)\1", function(i) return hold[tonumber(i)] end))
end
function App.tr(msg)
    if not (App.prefs and App.prefs.Indo) then return msg end
    msg = tostring(msg)
    local hit = cache[msg]
    if hit then return hit end
    local out, at = {}, 1
    while true do
        local a, b = msg:find("`.", at)
        local c = msg:find("\n", at, true)
        if c and (not a or c < a) then a, b = c, c end
        out[#out + 1] = segment(msg:sub(at, (a or 0) - 1))
        if not a then break end
        out[#out + 1] = msg:sub(a, b)
        at = b + 1
    end
    hit = table.concat(out)
    if n > 1500 then cache, n = {}, 0 end
    cache[msg], n = hit, n + 1
    return hit
end
local FIELD = { add_label_with_icon = { 3 }, add_label = { 3 }, add_textbox = { 2 }, add_smalltext = { 2 }, add_checkbox = { 3 },
    add_button = { 3 }, add_button_with_icon = { 3 }, add_text_input = { 3 }, end_dialog = { 3, 4 } }
function App.trDialog(script)
    if not (App.prefs and App.prefs.Indo) then return script end
    return (tostring(script):gsub("[^\n]+", function(line)
        local f = {}
        for part in (line .. "|"):gmatch("([^|]*)|") do f[#f + 1] = part end
        local want = FIELD[f[1]]
        if not want then return nil end
        for _, i in ipairs(want) do if f[i] and f[i] ~= "" then f[i] = App.tr(f[i]) end end
        local out = table.concat(f, "|")
        if line:sub(-1) ~= "|" then return out end
        return out .. "|"
    end))
end
end
local UI, Client, Render = UI, Client, Render
do
    local function props(p)
        if type(p) ~= "table" or not (App.prefs and App.prefs.Indo) then return p end
        local c = {}
        for k, v in pairs(p) do c[k] = v end
        if type(c.text) == "string" then c.text = App.tr(c.text) end
        if type(c.title) == "string" then c.title = App.tr(c.title) end
        if type(c.items) == "string" then c.items = App.tr(c.items) end
        return c
    end
    local function wrap(real, names, over)
        if type(real) ~= "table" and type(real) ~= "userdata" then return real end
        for _, k in ipairs(names) do
            if over[k] == nil then over[k] = real[k] end
        end
        return over
    end
    local ui, client, render = UI, Client, Render
    UI = wrap(ui, { "Button", "Checkbox", "Clear", "Create", "Get", "Input", "Remove", "Set", "Text", "Window" }, {
        Create = function(kind, id, p, ...) return ui.Create(kind, id, props(p), ...) end,
        Set = function(id, p, ...) return ui.Set(id, props(p), ...) end,
        Window = function(id, p, ...) return ui.Window(id, props(p), ...) end,
    })
    Client = wrap(client, { "GetCamera", "GetLocalState", "GetObjects", "GetPlayers", "GetScreen", "GetTiles", "ScreenToWorld", "SetLocalState", "SetSetting", "ShowDialog", "WorldToScreen" }, { ShowDialog = function(s) return client.ShowDialog(App.trDialog(s)) end })
    Render = wrap(render, { "Begin", "Clear", "Image", "Present", "Rect", "Text" }, { Text = function(p) return render.Text(props(p)) end })
end
App.info = {
    name         = "Shift Proxy",
    edition      = "dc.gg/shift",
    version      = "2.5",
    cloudUrl     = "http://78.154.103.40:14819",
    cloudSecret  = "shiftproxy",
    api          = "CGT Lua API (Lua 5.4)",
    whitelistUrl = "https://raw.githubusercontent.com/dodgedgit/whitelist/refs/heads/main/whitelist_cgt.txt",
    crimson      = { r = 220, g = 20,  b = 60  },
    darkRed      = { r = 120, g = 10,  b = 30  },
    charcoal     = { r = 28,  g = 28,  b = 32  },
    grey         = { r = 165, g = 165, b = 170 },
}
function Bank.utc()
    local t = os.time() % 86400
    return string.format("%02d:%02d:%02d", t // 3600, (t % 3600) // 60, t % 60)
end
function Social.plain(s) return (tostring(s or ""):gsub("`.", "")) end
function Util.clip(s) return (tostring(s or ""):match("^%s*(.-)%s*$")) end
function Util.commas(n)
    n = tonumber(n) or 0
    local neg = n < 0
    local s = string.format("%.0f", math.abs(n))
    local out = s:reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", "")
    return (neg and "-" or "") .. out
end
function Util.span(ms)
    local s = math.floor((ms or 0) / 1000)
    return string.format("%02d:%02d:%02d", s // 3600, (s % 3600) // 60, s % 60)
end
function Util.displayName(s)
    s = Social.plain(s):gsub("%[.-%]", ""):gsub("%(.-%)", "")
    return Util.clip(s:gsub("%s+", " "))
end
function Util.colorFix(s)
    s = tostring(s or ""):gsub("`d", "`p")
    local prev, iter = nil, 0
    repeat
        iter = iter + 1
        prev = s
        s = s:gsub("`[^`](%s*)(`[^`])", "%1%2")
        s = s:gsub("``(%s*)(`[^`])", "%1%2")
    until s == prev or iter >= 20
    s = s:gsub("`[^`]%s*$", ""):gsub("`+$", "")
    return s
end
function Util.shorten(s, max)
    if #s <= max then return s end
    s = s:sub(1, max)
    s = s:gsub("`$", "")
    return Util.colorFix(s)
end
Ui.echo = { console = true, prefix = "`4[`cS`6H`eI`2F`3T`4] `w" }
function App.print(msg, raw)
    msg = tostring(raw and msg or App.tr(msg))
    local line = msg:sub(1, 3) == "`4[" and msg:find("`3T`4]", 1, true) and msg or (Ui.echo.prefix .. msg)
    line = Util.colorFix(line)
    if Ui.echo.console then pcall(LogToConsole, line)
    else pcall(SendVariantList, { [0] = "OnConsoleMessage", [1] = line }) end
end
function App.unsupported()
    local missing = {}
    local function need(path, value)
        if value == nil then missing[#missing + 1] = path end
    end
    need("AddHook/Script.On", Script and Script.On)
    need("Script.Off", Script and Script.Off)
    need("Script.GetTime", Script and Script.GetTime)
    need("UI.Create", UI and UI.Create)
    need("UI.Set", UI and UI.Set)
    need("UI.Get", UI and UI.Get)
    need("Render.Begin", Render and Render.Begin)
    need("Client.GetPlayers", Client and Client.GetPlayers)
    need("Client.GetObjects", Client and Client.GetObjects)
    need("Client.GetTiles", Client and Client.GetTiles)
    need("Client.ShowDialog", Client and Client.ShowDialog)
    need("GetLocal", GetLocal)
    need("GetWorld", GetWorld)
    need("GetInventory", GetInventory)
    need("GetItemInfo", GetItemInfo)
    need("GetItemInfoList", GetItemInfoList)
    need("SendPacket", SendPacket)
    need("SendPacketRaw", SendPacketRaw)
    need("SendVariantList", SendVariantList)
    need("MakeRequest", MakeRequest)
    need("Sleep", Sleep)
    need("FlyPath", FlyPath)
    return missing
end
function Panel.overlay(msg)
    pcall(SendVariantList, { [0] = "OnTextOverlay", [1] = tostring(App.tr(msg)) })
end
do
    local missing = App.unsupported()
    if #missing > 0 then
        App.print("`4Cannot start: this is not a compatible CGT environment. Missing: " .. table.concat(missing, ", "))
        return
    end
end
App.state = {
    authorized = false,
    authStatus = "Verifying whitelist...",
    retryAuth  = false,
    unloaded   = false,
    section    = "Welcome",
    startedAt  = Script.GetTime(),
    hooks      = {},
    lastRefresh = 0,
    lastRender  = 0,
    logDirty    = true,
    pullCooldown = {},
    donateX = 0, donateY = 0,
    tradeTarget = "None",
    calcResult = "Waiting for input...",
    calcHistory = {},
    itemResults = "Type a name or ID and press Search.",
    fish = { enabled = false, state = "idle", bite = false, until_ = 0, x = 0, y = 0, cast = 0, caught = 0 },
    mag  = { running = false, queue = {}, idx = 0, waitUntil = 0, data = {}, report = "No scan yet.", progress = "" },
    afkSince = 0,
    showXY = false,
}
App.state.btk = { p1 = 0, p2 = 0, prize = 0, winner = nil, busy = false, seq = nil, seats = {}, ch = { active = false, busy = false, tiles = {}, status = "Idle", gen = 0 } }
Arena.BTK_POS = {
    { "Host Center", "BTKCenter" },
}
App.defaults = {
    ShowWindow     = { false },
    AntiDC = { false }, AfkAntiDC = { true }, AntiDCInterval = { 30, 10, 120 }, AntiDCMode = { 1, 1, 2 },
    BTKMode = { 2, 1, 2 }, BTKChandTiles = { 1, 1, 3 },
    Indo = { false },
    BTKPhone = { 53785, 0, 999999999 }, BTKAutoTimeout = { 90, 30, 1800 }, BTKStopWait = { 15, 3, 60 },
    BTKJoinWord = { "?gas" }, BTKTaxPct = { 5, 0, 50 }, BTKTaxShare = { 50, 0, 100 },
    BTKBet1List = { "" }, BTKBet2List = { "" }, BTKBreak1List = { "" }, BTKBreak2List = { "" }, BTKTaxList = { "" },
    BTKCenterX = { 0, 0, 5000 }, BTKCenterY = { 0, 0, 5000 },
    BTKSpot1X = { 0, 0, 5000 }, BTKSpot1Y = { 0, 0, 5000 }, BTKSpot2X = { 0, 0, 5000 }, BTKSpot2Y = { 0, 0, 5000 },
    BTKBet1X = { 0, 0, 5000 }, BTKBet1Y = { 0, 0, 5000 }, BTKBet2X = { 0, 0, 5000 }, BTKBet2Y = { 0, 0, 5000 },
    BTKTaxX = { 0, 0, 5000 }, BTKTaxY = { 0, 0, 5000 },
    GemTileOverlay = { true }, GemPop = { true }, FastDisp = { true },
    FastDrop = { false }, FastTrash = { false },
    ZoomEntity = { "" }, PullMinWL = { 0, 0, 2000000000 }, PullUnknown = { false }, PullBlacklistNames = { "" }, PullBlacklist = { "" },
    GhostFly       = { false }, TilePrediction = { false }, IndexedSprites = { false }, FrameCounter = { false },
    AntiPickup     = { false },
    MessageFilter  = { false }, FilterKeywords = { "" },
    WrenchMode     = { 0, 0, 4 },
    WrenchPullText = { "" }, WrenchKickText = { "" }, WrenchBanText = { "" },
    AutoPull       = { false },
    DonateMode     = { false },
    TeleMode       = { 0, 0, 6 }, AutoCVLocks = { true }, BodyWrench = { false },
    Watermark      = { false }, ColorIdx = { 1, 1, 11 }, EmojiIdx = { 1, 1, 9 },
    FishDir        = { 1, 1, 2 }, FishBait = { 5528, 1, 999999 },
    AfkMessage     = { "AFK - I'll be back soon." }, AfkBackMessage = { "I'm back!" },
    DonateAmount   = { 1, 1, 200 }, TradeAmount = { 1, 1, 200 },
}
for i = 1, 5 do App.defaults["Pull" .. i .. "X"] = { 0, 0, 9999 }; App.defaults["Pull" .. i .. "Y"] = { 0, 0, 9999 } end
App.defaults.CasinoMode = { 0, 0, 7 }; App.defaults.CasinoFormat = { 1, 1, 2 }; App.defaults.CasinoLewaMulti = { 5, 5, 8 }
App.defaults.CasinoLong = { true }; App.defaults.CasinoEcho = { false }; App.defaults.CasinoAlert = { true }
App.defaults.SpamEnabled = { false }; App.defaults.SpamTexts = { "" }; App.defaults.SpamInterval = { 5000, 2000, 600000 }
App.defaults.SBCopyText = { false }; App.defaults.SBText = { "" }; App.defaults.SBTag = { "`c#Shift" }; App.defaults.SBMax = { 1, 1, 999 }; App.defaults.SBDelay = { 3, 1, 60 }
App.defaults.SDBLine1 = { "" }; App.defaults.SDBLine2 = { "" }; App.defaults.SDBLine3 = { "" }
App.defaults.SDBMax = { 1, 1, 999 }; App.defaults.SDBExtraTimer = { 0, 0, 60 }
App.defaults.LingoMine = { "en" }; App.defaults.LingoTheirs = { "id" }; App.defaults.LingoModel = { "gemini-flash-latest" }
App.defaults.LingoStyle = { "natural and casual" }; App.defaults.LingoColor = { "5" }; App.defaults.LingoOriginal = { false }
App.defaults.PnbDelay = { 250, 200, 2000 }
App.defaults.CollectRange = { 3, 1, 5 }; App.defaults.CollectDelay = { 250, 200, 2000 }
App.defaults.RainbowDelay = { 700, 300, 5000 }; App.defaults.PullDelay = { 750, 500, 5000 }; App.defaults.SowDelay = { 300, 200, 2000 }
App.defaults.HostCfg = { "" }
App.defaults.ChatBox = { "" }
App.prefs = {}
App.settings = {}
function App.settings.reset()
    for key, spec in pairs(App.defaults) do App.prefs[key] = spec[1] end
end
function App.settings.set(key, value)
    local spec = App.defaults[key]
    if not spec then return nil end
    local want = type(spec[1])
    if want == "boolean" then
        App.prefs[key] = (value == true or value == 1 or value == "1" or value == "true")
    elseif want == "number" then
        local n = tonumber(value)
        if not n then n = spec[1] end
        n = math.floor(n)
        if spec[2] and n < spec[2] then n = spec[2] end
        if spec[3] and n > spec[3] then n = spec[3] end
        if key == "BTKChandTiles" then n = (n <= 1) and 1 or 3 end
        App.prefs[key] = n
    else
        App.prefs[key] = tostring(value or ""):gsub("[\r\n]", " "):sub(1, 2000)
    end
    if App.cloud and App.cloud.touch then App.cloud.touch(key) end
    return App.prefs[key]
end
App.settings.reset()
Tracker.LOG_ORDER = { "General", "Commands", "Inventory", "Casino", "Errors" }
Tracker.LOGS = {}
for _, c in ipairs(Tracker.LOG_ORDER) do Tracker.LOGS[c] = {} end
Tracker.MAX_LOGS = 150
function Tracker.write(category, msg)
    local list = Tracker.LOGS[category] or Tracker.LOGS.General
    msg = Social.plain(msg)
    if list[1] and list[1].msg == msg then
        list[1].count = list[1].count + 1
    else
        table.insert(list, 1, { msg = msg, count = 1, at = Bank.utc() })
        if #list > Tracker.MAX_LOGS then table.remove(list) end
    end
    App.state.logDirty = true
    if category == "Errors" then pcall(Log, "[Shift] " .. msg) end
end
Tracker.LEDGER = { since = os.time(), totals = { Collected = {}, Dropped = {} }, n = { Collected = 0, Dropped = 0 }, worlds = {}, events = {} }
function Tracker.ledgerReset() Tracker.LEDGER = { since = os.time(), totals = { Collected = {}, Dropped = {} }, n = { Collected = 0, Dropped = 0 }, worlds = {}, events = {} } end
function Tracker.ledgerWorld()
    local ok, w = pcall(GetWorld)
    if ok and type(w) == "table" and w.name and tostring(w.name) ~= "" then return Social.plain(tostring(w.name)):upper() end
    return "NONE"
end
function Tracker.record(kind, item, count)
    count = tonumber(count) or 0
    item = Util.clip(tostring(item or ""))
    if count <= 0 or item == "" or not Tracker.LEDGER.totals[kind] then return end
    local L, w = Tracker.LEDGER, Tracker.ledgerWorld()
    L.totals[kind][item] = (L.totals[kind][item] or 0) + count
    L.n[kind] = L.n[kind] + count
    L.worlds[w] = L.worlds[w] or { Collected = {}, Dropped = {} }
    L.worlds[w][kind][item] = (L.worlds[w][kind][item] or 0) + count
    table.insert(L.events, 1, { at = Bank.utc(), kind = kind, item = item, count = count, world = w })
    if #L.events > 300 then L.events[#L.events] = nil end
    App.state.logDirty = true
end
function Tracker.ledgerTop(map, limit)
    local arr = {}
    for item, n in pairs(map) do arr[#arr + 1] = { item = item, n = n } end
    table.sort(arr, function(a, b) if a.n ~= b.n then return a.n > b.n end return a.item < b.item end)
    local out = {}
    for i = 1, math.min(limit or 8, #arr) do out[#out + 1] = arr[i].n .. " " .. arr[i].item end
    local more = #arr - #out
    return out, more, #arr
end
function Tracker.ledgerAge()
    local t = math.max(0, os.time() - Tracker.LEDGER.since)
    if t >= 3600 then return string.format("%dh %02dm", t // 3600, (t % 3600) // 60) end
    return string.format("%dm %02ds", t // 60, t % 60)
end
function Tracker.ledgerLines(mode, arg)
    local L, lines = Tracker.LEDGER, {}
    local function block(title, map, limit)
        local top, more, kinds = Tracker.ledgerTop(map, limit)
        lines[#lines + 1] = "`9" .. title .. " `8(" .. kinds .. " kinds)"
        if #top == 0 then lines[#lines + 1] = "  `8nothing yet"; return end
        for _, t in ipairs(top) do lines[#lines + 1] = "  `w" .. t end
        if more > 0 then lines[#lines + 1] = "  `8+" .. more .. " more (use /logs all)" end
    end
    local function locks(map)
        local parts = {}
        for _, label in ipairs(Tracker.collect.LABELS) do
            local n = 0
            for item, c in pairs(map) do if item:find(label, 1, true) then n = n + c end end
            if n > 0 then parts[#parts + 1] = n .. " " .. label end
        end
        return table.concat(parts, ", ")
    end
    if mode == "recent" then
        local n = math.max(1, math.min(30, tonumber(arg) or 10))
        lines[#lines + 1] = "`9Latest " .. n .. " events"
        for i = 1, math.min(n, #L.events) do
            local e = L.events[i]
            lines[#lines + 1] = "  `8" .. e.at .. " " .. (e.kind == "Collected" and "`2+" or "`4-") .. e.count .. " `w" .. e.item .. " `8@ " .. e.world
        end
        if #L.events == 0 then lines[#lines + 1] = "  `8nothing yet" end
    elseif mode == "world" then
        local w = Tracker.ledgerWorld()
        local d = L.worlds[w]
        lines[#lines + 1] = "`9This world`0: `c" .. w
        if not d then lines[#lines + 1] = "  `8nothing recorded here yet"; return lines end
        block("Collected", d.Collected, tonumber(arg) or 10); block("Dropped", d.Dropped, tonumber(arg) or 10)
    elseif mode == "worlds" then
        local arr = {}
        for w, d in pairs(L.worlds) do
            local c, dr = 0, 0
            for _, n in pairs(d.Collected) do c = c + n end
            for _, n in pairs(d.Dropped) do dr = dr + n end
            arr[#arr + 1] = { w = w, c = c, d = dr }
        end
        table.sort(arr, function(a, b) return a.c + a.d > b.c + b.d end)
        lines[#lines + 1] = "`9Worlds this session `8(" .. #arr .. ")"
        for i = 1, math.min(tonumber(arg) or 10, #arr) do lines[#lines + 1] = "  `c" .. arr[i].w .. " `8| `2+" .. arr[i].c .. " `4-" .. arr[i].d end
        if #arr == 0 then lines[#lines + 1] = "  `8nothing yet" end
    elseif mode == "collected" or mode == "drops" or mode == "all" then
        local limit = tonumber(arg) or (mode == "all" and 40 or 15)
        if mode ~= "drops" then block("Collected", L.totals.Collected, limit) end
        if mode ~= "collected" then block("Dropped", L.totals.Dropped, limit) end
    else
        lines[#lines + 1] = "`9Session ledger `8(" .. Tracker.ledgerAge() .. ")`9  Collected`0: `2" .. L.n.Collected .. "`9  Dropped`0: `4" .. L.n.Dropped
        local lk = locks(L.totals.Collected)
        if lk ~= "" then lines[#lines + 1] = "`9Locks collected`0: `c" .. lk end
        block("Top collected", L.totals.Collected, 6)
        block("Top dropped", L.totals.Dropped, 6)
        lines[#lines + 1] = "`8/logs collected | drops | recent [n] | world | worlds | all | clear"
    end
    return lines
end
function Tracker.ledgerSummary()
    local L = Tracker.LEDGER
    return "`9Ledger `8(" .. Tracker.ledgerAge() .. ")`9  Collected`0: `2" .. L.n.Collected .. "`9  Dropped`0: `4" .. L.n.Dropped .. "`9  Worlds`0: `c" .. (function() local c = 0; for _ in pairs(L.worlds) do c = c + 1 end; return c end)()
end
Ui.chat = { q = {}, count = 0, lastAt = 0, lastText = nil, lastTries = 0,
    gap = 800, baseGap = 800, minGap = 400, maxGap = 4000, holdUntil = 0, lastSpamAt = 0, spamHits = 0,
    MAXQ = 40, recent = {}, now = function() return Script.GetTime() end }
Ui.chat.on = function() return true end
Ui.chat.PREFIX = "`4[`cS`6H`eI`2F`3T`4] "
Ui.chat.PALETTE = { "`p", "`3", "`a", "`5", "`2", "`c" }
function Ui.chat.tint(s)
    local i = 0
    s = s:gsub("`w", function() i = i + 1; return Ui.chat.PALETTE[(i - 1) % #Ui.chat.PALETTE + 1] end)
    return (s:gsub("``", function() i = i + 1; return Ui.chat.PALETTE[(i - 1) % #Ui.chat.PALETTE + 1] end))
end
Ui.chat.WORDS = {
    { "Enabled", "`2" }, { "Disabled", "`4" }, { "started", "`2" }, { "stopped", "`4" }, { "Collected", "`a" }, { "Injected", "`2" },
    { "Dropped", "`6" }, { "Prize", "`6" }, { "wins", "`2" }, { "WIN", "`2" }, { "DRAW", "`9" }, { "Draw", "`9" },
    { "Left", "`3" }, { "Right", "`c" }, { "Tax", "`c" }, { "tax", "`c" }, { "Bets", "`5" }, { "bets", "`5" },
    { "Round", "`5" }, { "Chandelier", "`p" }, { "Remote", "`a" }, { "Auto", "`3" }, { "Waiting", "`3" },
}
function App.alert(msg)
    if tostring(msg):sub(1, 2) == "`4" or not Ui.chat.on() then App.print(Ui.chat.fmt(App.tr(msg))) end
    Tracker.write("General", msg)
    Ui.chat.send(msg)
end
function Ui.chat.fmt(msg)
    local s = Social.plain(msg)
    local name = s:match("^(.-)%s+is now ON%s*$")
    if name then s = "Enabled " .. name else
        name = s:match("^(.-)%s+is now OFF%s*$")
        if name then s = "Disabled " .. name end
    end
    for _, w in ipairs(Ui.chat.WORDS) do s = s:gsub("%f[%a]" .. w[1] .. "%f[%A]", w[2] .. "%0`w") end
    s = s:gsub("(%d[%d,]*) (Black GL)", "\1`b%1 %2`w"):gsub("(%d[%d,]*) (BGL)", "\1`e%1 %2`w")
    s = s:gsub("(%d[%d,]*) (DL)", "\1`1%1 %2`w"):gsub("(%d[%d,]*) (WL)", "\1`9%1 %2`w")
    local src = s
    s = src:gsub("()(%d[%d,%.]*)", function(pos, n)
        local p1 = pos > 1 and src:sub(pos - 1, pos - 1) or ""
        local p2 = pos > 2 and src:sub(pos - 2, pos - 2) or ""
        if p1 == "`" or p2 == "`" or p1 == "\1" then return nil end
        return "`6" .. n .. "`w"
    end)
    s = s:gsub("\1", "")
    local k = 0
    s = s:gsub("%S+", function(tok)
        if tok:find("`", 1, true) then return nil end
        k = k + 1
        return Ui.chat.PALETTE[(k * 3) % #Ui.chat.PALETTE + 1] .. tok
    end)
    return Ui.chat.tint(Ui.chat.PREFIX .. s)
end
function Ui.chat.name(raw)
    raw = tostring(raw or "nil")
    local code = raw:match("^`(.)")
    if code and code ~= "w" and code ~= "0" and code ~= "o" then return raw end
    local plain = Social.plain(raw)
    local sum = 0
    for i = 1, #plain do sum = sum + plain:byte(i) end
    return Ui.chat.PALETTE[sum % #Ui.chat.PALETTE + 1] .. plain
end
function Ui.chat.push(text, front, raw)
    text = Util.colorFix(text)
    if #text > 120 then text = Ui.chat.PREFIX .. Social.plain(text):gsub("^%[SHIFT%]%s*", "") end
    text = Util.shorten(text, 120)
    if text == "" then return end
    local t = Ui.chat.now()
    if not raw then
        if Ui.chat.recent[text] and t - Ui.chat.recent[text] < 1200 then return end
        Ui.chat.recent[text] = t
        if Ui.chat.q[#Ui.chat.q] == text then return end
        if (Ui.chat.pruneAt or 0) < t then
            Ui.chat.pruneAt = t + 30000
            local n = 0
            for k, at in pairs(Ui.chat.recent) do
                if t - at > 5000 then Ui.chat.recent[k] = nil else n = n + 1 end
            end
            if n > 256 then Ui.chat.recent = {} end
        end
    end
    if front then table.insert(Ui.chat.q, 1, text) else Ui.chat.q[#Ui.chat.q + 1] = text end
    if #Ui.chat.q > Ui.chat.MAXQ then
        table.remove(Ui.chat.q, front and #Ui.chat.q or 1)
        Ui.chat.dropped = (Ui.chat.dropped or 0) + 1
        if Tracker.write then Tracker.write("Errors", "Chat queue full: dropped a message (" .. Ui.chat.dropped .. " total). Try /chatgap lower or wait for it to drain.") end
    end
end
function Ui.chat.onConsole(d)
    local low = Social.plain(d):lower()
    if not (low:find("spam detected", 1, true) or low:find("before typing anything else", 1, true)) then return end
    local O, t = Ui.chat, Ui.chat.now()
    O.spamHits, O.lastSpamAt = O.spamHits + 1, t
    O.gap = math.min(O.maxGap, O.gap + 400)
    O.holdUntil = t + 2500
    if O.lastText and t - O.lastAt < 4000 and O.lastTries < 3 and O.q[1] ~= O.lastText then
        O.lastTries = O.lastTries + 1
        table.insert(O.q, 1, O.lastText)
    end
    Tracker.write("General", "Server flagged chat as spam: slowing announcements to " .. O.gap .. " ms.")
end
function Ui.chat.send(msg, force)
    msg = tostring(msg or "")
    Ui.chat.count = Ui.chat.count + 1
    if msg == "" or (not force and msg:sub(1, 2) == "`4") then return end
    if not Ui.chat.on() then return end
    Ui.chat.push(Ui.chat.fmt(App.tr(msg)))
end
function Ui.chat.sendRaw(text)
    Ui.chat.count = Ui.chat.count + 1
    if Ui.chat.on() then Ui.chat.push(Ui.chat.tint(Ui.chat.PREFIX .. tostring(App.tr(text or "")))) end
end
function Ui.chat.chat(text, front)
    Ui.chat.count = Ui.chat.count + 1
    Ui.chat.push(tostring(text or ""), front, true)
end
function Ui.chat.pump()
    local O = Ui.chat
    if #O.q == 0 then return end
    local t = O.now()
    if t < O.holdUntil or t - O.lastAt < O.gap then return end
    O.lastAt = t
    local text = table.remove(O.q, 1)
    if text ~= O.lastText then O.lastTries = 0 end
    O.lastText = text
    pcall(SendPacket, 2, "action|input\n|text|" .. text)
    if O.gap > O.baseGap and t - O.lastSpamAt > 30000 then O.gap = math.max(O.baseGap, O.gap - 100) end
end
Bank.locks = {
    { key = "wl",  name = "Creativeps World Lock",     fallback = 242,   label = "World Lock" },
    { key = "dl",  name = "Creativeps Diamond Lock",   fallback = 1796,  label = "Diamond Lock" },
    { key = "bgl", name = "Creativeps Blue Gem Lock",  fallback = 7188,  label = "Blue Gem Lock" },
    { key = "blk", name = "Creativeps Black Gem Lock", fallback = 11550, label = "Black Gem Lock" },
}
function App.owned(id)
    local total = 0
    local ok, inv = pcall(GetInventory)
    if ok and type(inv) == "table" then
        for _, it in ipairs(inv) do if it.id == id then total = total + (it.amount or 0) end end
    end
    return total
end
function Bank.lockId(lock)
    if lock.id then return lock.id end
    local ok, info = pcall(GetItemInfo, lock.name)
    if ok and type(info) == "table" and (info.id or 0) > 0 then lock.id = info.id else lock.id = lock.fallback end
    return lock.id
end
function Bank.lockByKey(key) for _, l in ipairs(Bank.locks) do if l.key == key then return l end end end
function Social.self()
    local ok, me = pcall(GetLocal)
    if not ok or type(me) ~= "table" then return nil end
    local id = tonumber(me.netid or me.netID) or -1
    local px = tonumber(me.pos and me.pos.x or me.posX) or 0
    local py = tonumber(me.pos and me.pos.y or me.posY) or 0
    if id ~= -1 or px ~= 0 or py ~= 0 then return me end
end
function Social.playerName(netid)
    netid = tonumber(netid)
    local ok, p = pcall(GetPlayer, netid)
    if ok and type(p) == "table" and p.name then
        local n = Util.displayName(p.name)
        return n ~= "" and n or "Player"
    end
    return "Player"
end
function Social.speak(text, front) Ui.chat.chat(text, front) end
function Social.expand(template, who)
    return (tostring(template):gsub("{GrowID}", function() return who end))
end
function Social.authorize()
    local uid
    for _ = 1, 240 do
        local ok, me = pcall(GetLocal)
        uid = ok and type(me) == "table" and tonumber(me.userid or me.userID) or nil
        if uid and uid > 0 then break end
        Sleep(250)
        if App.state.unloaded then return false, "Stopped." end
    end
    if not uid or uid <= 0 then return false, "Not logged in: could not read your account ID." end
    local ok, resp = pcall(MakeRequest, App.info.whitelistUrl, "GET", {}, "", 10000)
    if not ok or type(resp) ~= "table" then return false, "Whitelist service unreachable." end
    if resp.status ~= 200 then
        return false, "Whitelist service returned HTTP " .. tostring(resp.status) .. "."
    end
    local body = resp.content
    if type(body) ~= "string" or body == "" then return false, "Whitelist response was empty." end
    local entries = 0
    for line in body:gmatch("[^\r\n]+") do
        local id = line:match("^%s*(%d+)")
        if id then
            entries = entries + 1
            if tonumber(id) == uid then return true, "Authorized" end
        end
    end
    if entries == 0 then return false, "Whitelist response was malformed (no valid entries)." end
    return false, "Access denied: this account is not on the CGT whitelist."
end
function Tracker.reply(body) SendPacket(2, "action|dialog_return\n" .. body) end
function World.tilePos()
    local me = Social.self()
    if not me then return nil end
    local px = tonumber(me.pos and me.pos.x or me.posX)
    local py = tonumber(me.pos and me.pos.y or me.posY)
    if px and py then
        local tx, ty = math.floor(px / 32), math.floor(py / 32)
        App.state.lastPos = { x = tx, y = ty }
        return tx, ty
    end
end
function World.tilePosAny()
    local x, y = World.tilePos()
    if x then return x, y end
    if App.state.lastPos then return App.state.lastPos.x, App.state.lastPos.y end
end
App.commands, App.commandList = {}, {}
function App.command(name, usage, desc, fn)
    if App.commands[name] then Tracker.write("Errors", "Duplicate command ignored: /" .. name); return end
    App.commands[name] = fn
    App.commandList[#App.commandList + 1] = { name = name, usage = usage, desc = desc }
end
App.GENERAL = {
    { key = "GhostFly",       label = "Ghost Fly (Modfly equivalent)", apply = function(v) return EditToggle("Ghost Fly", v) end },
    { key = "TilePrediction", label = "Tile Prediction",               apply = function(v) return EditToggle("Tile Prediction", v) end },
    { key = "IndexedSprites", label = "Indexed sprite rendering",      apply = function(v) return EditToggle("Indexed sprite rendering", v) end },
    { key = "FrameCounter",   label = "Frame counter",                 apply = function(v) return Client.SetSetting("frameCounter", v) end },
    { key = "AntiPickup",     label = "Anti-Pickup (cancel pickup packets)" },
    { key = "MessageFilter",  label = "Console message filter (Hide Spammer / Block SB)" },
}
function App.setToggle(key, value)
    value = App.settings.set(key, value)
    for _, t in ipairs(App.GENERAL) do
        if t.key == key and t.apply then
            local ok, queued = pcall(t.apply, value)
            if not ok or queued == false then
                Tracker.write("Errors", t.label .. ": the client refused or could not queue this change.")
            end
        end
    end
end
function App.filterMatches(message)
    if not App.prefs.MessageFilter or App.prefs.FilterKeywords == "" then return false end
    local clean = Social.plain(message):lower()
    for word in App.prefs.FilterKeywords:gmatch("[^,]+") do
        word = Util.clip(word):lower()
        if word ~= "" and clean:find(word, 1, true) then return true end
    end
    return false
end
Social.WRENCH_LABELS  = { "Off", "Pull", "Kick", "Ban", "Trade" }
Social.WRENCH_BUTTONS = { nil, "pull", "kick", "world_ban", "trade" }
Social.WRENCH_TEXT    = { nil, "WrenchPullText", "WrenchKickText", "WrenchBanText" }
function Bank.donateReady()
    if not App.prefs.DonateMode or App.state.donateX == 0 then
        App.alert("`4Enable Donate Mode and wrench a Donation Box first.")
        return false
    end
    return true
end
function Bank.donateBody(id, amount)
    return string.format("dialog_name|donate_item|\nx|%d|\ny|%d|\nitem|%d|\ndoncount|%d|\noptNote|",
        App.state.donateX, App.state.donateY, id, amount)
end
function Social.runWrench(netid)
    local mode = App.prefs.WrenchMode
    local button = Social.WRENCH_BUTTONS[mode + 1]
    if not button then return false end
    Tracker.reply("dialog_name|popup\nnetID|" .. netid .. "|\nbuttonClicked|" .. button)
    if button == "pull" then Social.puller.remember(netid) end
    local who = Social.playerName(netid)
    if mode == 4 then App.state.tradeTarget = who end
    local key = Social.WRENCH_TEXT[mode + 1]
    if key and App.prefs[key] ~= "" then Social.speak(Social.expand(App.prefs[key], who))
    else
        local okp, pl = pcall(GetPlayer, netid)
        Ui.chat.sendRaw("`w" .. Social.WRENCH_LABELS[mode + 1] .. " `w" .. Ui.chat.name((okp and type(pl) == "table" and pl.name) or who) .. "`w")
    end
    Tracker.write("General", "Wrench " .. Social.WRENCH_LABELS[mode + 1] .. " -> " .. who)
    return true
end
App.pending = {}
function App.later(delayMs, fn) App.pending[#App.pending + 1] = { at = Script.GetTime() + delayMs, fn = fn } end
function Bank.donate(lock, amount)
    if not Bank.donateReady() then return end
    amount = math.floor(tonumber(amount) or 0)
    if amount < 1 then App.alert("`4Enter an amount of 1 or more."); return end
    local id = Bank.lockId(lock)
    if App.owned(id) < amount then App.alert("`4Not enough " .. lock.label .. "."); return end
    Tracker.reply(Bank.donateBody(id, amount))
    App.alert("Donating " .. amount .. " " .. lock.label)
end
function Bank.forEachOwnedLock(fn)
    local step = 0
    for i = #Bank.locks, 1, -1 do
        local id = Bank.lockId(Bank.locks[i]); local n = App.owned(id)
        if n > 0 then step = step + 1; App.later(step * 750, function() fn(id, n) end) end
    end
    return step
end
function Bank.donateAll()
    if not Bank.donateReady() then return end
    local n = Bank.forEachOwnedLock(function(id, count) Tracker.reply(Bank.donateBody(id, count)) end)
    App.alert(n > 0 and "Donating all locks..." or "`4No locks to donate.")
end
function Bank.takeAllDonations()
    if not Bank.donateReady() then return end
    Tracker.reply(string.format("dialog_name|donate_edit|\nx|%d|\ny|%d|\nbuttonClicked|withdrawall", App.state.donateX, App.state.donateY))
end
function Bank.tradeAdd(lock, amount)
    amount = math.floor(tonumber(amount) or 0)
    if amount < 1 then App.alert("`4Enter an amount of 1 or more."); return end
    local id = Bank.lockId(lock)
    if App.owned(id) < amount then App.alert("`4Not enough " .. lock.label .. "."); return end
    Tracker.reply("dialog_name|trade\nitem_trade|" .. id .. "|\nitem_count|" .. amount)
end
function Bank.tradeAll()
    local n = Bank.forEachOwnedLock(function(id, count)
        Tracker.reply("dialog_name|trade\nitem_trade|" .. id .. "|\nitem_count|" .. count)
    end)
    if n == 0 then App.alert("`4No locks to trade.") end
end
function Bank.tradeClear()
    for i = 1, #Bank.locks do
        App.later(i * 750, function() SendPacket(2, "action|rem_trade\nitemID|" .. Bank.lockId(Bank.locks[i]) .. "\n") end)
    end
end
Panel.dialogs = {}
Arena.host = {}
function Bank.dropLock(lock, amount)
    amount = math.floor(tonumber(amount) or 0)
    if not lock or amount < 1 then App.alert("`4Usage: enter an amount of 1 or more."); return end
    Arena.host.dropCmd(Bank.lockId(lock), amount)
end
function Tracker.balanceSummary()
    local parts = {}
    for _, l in ipairs(Bank.locks) do
        local n = App.owned(Bank.lockId(l))
        if n > 0 then parts[#parts + 1] = n .. " " .. l.label end
    end
    local gems
    local ok, info = pcall(GetPlayerInfo)
    if ok and type(info) == "table" then gems = info.gems end
    return "Locks: " .. (#parts > 0 and table.concat(parts, ", ") or "none")
        .. (gems and ("  |  Gems: " .. Util.commas(gems)) or "")
end
Panel.TELE_LABELS  = { "Off", "Buy Diamond Lock", "Buy Blue Gem Lock", "Convert DL to BGL",
                       "Buy Champagne", "Buy Champagne (Black Gems)", "Buy Champagne (Bulk)" }
App.TELE_ACTIONS = { nil, "dlconvert", "bglconvert2", "bglconvert", "getchamp", "getchamp2", "getchamp3" }
Bank.phone = { NUM = 53785,
              ID  = 3898,
              autoUntil = 0 }
Bank.phone.RESULT_DIALOGS = { "Wow, that's fast delivery", "One Champagne Bottle", "exchange for 100 Diamond Lock" }
function Bank.phone.action() return App.TELE_ACTIONS[(tonumber(App.prefs.TeleMode) or 0) + 1] end
function Bank.phone.set(mode)
    mode = math.floor(tonumber(mode) or 0)
    if mode < 0 or mode >= #Panel.TELE_LABELS then mode = 0 end
    App.settings.set("TeleMode", mode)
    App.alert(mode == 0 and "Disabled Telephone Auto-Buy" or ("Enabled Telephone: " .. Panel.TELE_LABELS[mode + 1]))
end
function Bank.phone.ret(x, y, button)
    Tracker.reply(string.format("dialog_name|telephone\nnum|%d|\nx|%s|\ny|%s|\nbuttonClicked|%s", Bank.phone.NUM, tostring(x), tostring(y), button))
end
function Bank.phone.find()
    local px, py = World.tilePos()
    if not px then return nil end
    local x0, y0 = math.max(px - 3, 0), math.max(py - 3, 0)
    local ok, tiles = pcall(Client.GetTiles, x0, y0, px + 3 - x0 + 1, py + 3 - y0 + 1)
    if not ok or type(tiles) ~= "table" then return nil end
    local bx, by, best
    for _, t in ipairs(tiles) do
        if type(t) == "table" and t.fg == Bank.phone.ID and tonumber(t.x) and tonumber(t.y) then
            local d = math.max(math.abs(t.x - px), math.abs(t.y - py))
            if d <= 3 and (not best or d < best) then best, bx, by = d, t.x, t.y end
        end
    end
    return bx, by
end
function Bank.phone.autoRunning() return Script.GetTime() < Bank.phone.autoUntil end
Tracker.collect = { active = false, lastAt = 0, totals = {}, order = {}, graceUntil = 0, QUIET = 1500, WORLD_GRACE = 3000 }
Tracker.collect.LABELS = { "Black Gem Lock", "Blue Gem Lock", "Diamond Lock", "World Lock" }
function Tracker.collect.reset() Tracker.collect.active = false; Tracker.collect.totals = {}; Tracker.collect.order = {}; Tracker.collect.lastAt = 0 end
function Tracker.collect.enterWorld() Tracker.collect.reset(); Tracker.collect.graceUntil = Script.GetTime() + Tracker.collect.WORLD_GRACE end
function Tracker.collect.isSystemLine(raw)
    local low = Social.plain(raw):lower()
    if low:find("cp:_pl:", 1, true) or low:find("_oid:_ct:", 1, true) then return false end
    if low:match("^%s*<") then return false end
    if low:find("[shift]", 1, true) then return false end
    return true
end
function Tracker.collect.parse(raw)
    local count, rest = Social.plain(raw):match("Collected%s+(%d+)%s+(.+)")
    if not count then return nil end
    rest = rest:gsub("%.?%s*Rarity:.*$", ""):gsub("%.%s*$", "")
    return tonumber(count), rest
end
function Tracker.collect.lockLabel(item)
    for _, l in ipairs(Tracker.collect.LABELS) do if item:find(l, 1, true) then return l end end
end
function Tracker.collect.onConsole(raw)
    if not Tracker.collect.isSystemLine(raw) then return end
    local count, item = Tracker.collect.parse(raw)
    if not count then return end
    Tracker.record("Collected", item, count)
    if (App.state.btk and App.state.btk.busy) or Script.GetTime() < ((App.state.btk and App.state.btk.quietUntil) or 0) then return end
    Tracker.write("Inventory", "Collected " .. count .. " " .. item)
    local label = Tracker.collect.lockLabel(item)
    if not label then return end
    local now = Script.GetTime()
    if now < Tracker.collect.graceUntil then return end
    if not Tracker.collect.active then Tracker.collect.active = true; Tracker.collect.totals = {}; Tracker.collect.order = {} end
    if not Tracker.collect.totals[label] then Tracker.collect.totals[label] = 0; Tracker.collect.order[#Tracker.collect.order + 1] = label end
    Tracker.collect.totals[label] = Tracker.collect.totals[label] + count
    Tracker.collect.lastAt = now
    Bank.phone.autoConvert(label, count)
end
function Tracker.collect.pump()
    if not Tracker.collect.active or Script.GetTime() - Tracker.collect.lastAt < Tracker.collect.QUIET then return end
    local parts = {}
    for _, label in ipairs(Tracker.collect.order) do parts[#parts + 1] = Tracker.collect.totals[label] .. " " .. label end
    Tracker.collect.reset()
    if #parts > 0 then Ui.chat.send("Collected " .. table.concat(parts, ", ")) end
end
Social.COLOR_NAMES  = { "Default", "White", "Light Grey", "Cyan", "Blue", "Green", "Yellow", "Orange", "Pink", "Red", "Purple" }
Social.COLOR_CODES  = { "`0", "`w", "`7", "`c", "`3", "`2", "`9", "`6", "`p", "`4", "`#" }
Social.EMOJI_NAMES  = { "None", "Random (all growmojis)", "Smile", "Cool", "Heart", "Grin", "Wink", "Party", "Wow" }
Social.EMOJI_CODES  = { "", "", "(smile)", "(cool)", "(heart)", "(grin)", "(wink)", "(party)", "(wow)" }
Social.EMOJI_POOL = {
    "sigh", "mad", "smile", "tongue", "wow", "no", "shy", "wink", "music", "lol", "yes", "love", "megaphone", "heart", "cool", "kiss", "agree", "see-no-evil", "dance", "build", "wl", "grow", "gems", "gtoken", "plead", "vend", "evil", "pizza", "alien", "clap", "turkey", "gift", "cake", "heartarrow", "shamrock", "grin", "ill", "oops", "sleep", "punch", "bheart", "cry", "party", "bunny", "cactus", "peace", "terror", "troll", "halo", "nuke", "pine", "football", "fireworks", "song", "ghost", "eyes", "weary", "moyai",
}
Social.emojiBag, Social.lastEmoji = {}, nil
function Social.nextEmoji()
    if #Social.emojiBag == 0 then
        for i, e in ipairs(Social.EMOJI_POOL) do Social.emojiBag[i] = e end
        for i = #Social.emojiBag, 2, -1 do
            local j = math.random(i)
            Social.emojiBag[i], Social.emojiBag[j] = Social.emojiBag[j], Social.emojiBag[i]
        end
        if #Social.emojiBag > 1 and Social.emojiBag[#Social.emojiBag] == Social.lastEmoji then Social.emojiBag[1], Social.emojiBag[#Social.emojiBag] = Social.emojiBag[#Social.emojiBag], Social.emojiBag[1] end
    end
    Social.lastEmoji = table.remove(Social.emojiBag)
    return Social.lastEmoji
end
Social.SKIN_PRESETS = {
    { "Black", 0, 0, 0 }, { "White", 255, 255, 255 }, { "Red", 255, 0, 0 }, { "Yellow", 255, 255, 0 },
    { "Green", 0, 255, 0 }, { "Blue", 0, 102, 255 }, { "Purple", 153, 25, 230 }, { "Pink", 255, 102, 204 },
}
math.randomseed(os.time())
function Social.setSkin(r, g, b)
    Tracker.reply(string.format("dialog_name|skinpicker\nred|%d\ngreen|%d\nblue|%d\ntransparency|0", r, g, b))
end
Social.WM_PREFIX = "`4[`cS`6H`eI`2F`3T`4]"
function Social.decorateChat(text)
    if Social.plain(text):sub(1, 7):upper() == "[SHIFT]" then return nil end
    local color = App.prefs.ColorIdx > 1 and Social.COLOR_CODES[App.prefs.ColorIdx] or "`w"
    local emoji = "(" .. Social.nextEmoji() .. ")"
    local out = Social.WM_PREFIX .. emoji .. "`w: " .. color .. text
    if #out > 120 then out = "[SHIFT]" .. emoji .. ": " .. text end
    if #out > 120 then return nil end
    return out
end
function Util.calculate(expr)
    local s = tostring(expr or ""):gsub("%s+", "")
    if s == "" then return nil, "Empty expression" end
    if s:find("[^%d%+%-%*/%%%.%(%)]") then return nil, "Unsupported character" end
    local pos = 1
    local expression
    local function peek() return s:sub(pos, pos) end
    local function number()
        local n = s:match("^%d*%.?%d+", pos) or s:match("^%d+%.?", pos)
        if not n then error("Number expected at position " .. pos, 0) end
        pos = pos + #n
        return tonumber(n)
    end
    local function factor()
        local c = peek()
        if c == "-" then pos = pos + 1; return -factor() end
        if c == "+" then pos = pos + 1; return factor() end
        if c == "(" then
            pos = pos + 1
            local v = expression()
            if peek() ~= ")" then error("Missing )", 0) end
            pos = pos + 1
            return v
        end
        return number()
    end
    local function term()
        local v = factor()
        while true do
            local c = peek()
            if c == "*" then pos = pos + 1; v = v * factor()
            elseif c == "/" then
                pos = pos + 1
                local d = factor()
                if d == 0 then error("Division by zero", 0) end
                v = v / d
            elseif c == "%" then
                pos = pos + 1
                local d = factor()
                if d == 0 then error("Modulo by zero", 0) end
                v = math.fmod(v, d)
            else return v end
        end
    end
    expression = function()
        local v = term()
        while true do
            local c = peek()
            if c == "+" then pos = pos + 1; v = v + term()
            elseif c == "-" then pos = pos + 1; v = v - term()
            else return v end
        end
    end
    local ok, result = pcall(function()
        local v = expression()
        if pos <= #s then error("Unexpected '" .. peek() .. "'", 0) end
        return v
    end)
    if not ok then return nil, tostring(result) end
    return result, s
end
function Util.runCalc(expr)
    local value, info = Util.calculate(expr)
    if value == nil then
        App.state.calcResult = "Error: " .. tostring(info)
        return false, App.state.calcResult
    end
    local shown = (value % 1 == 0 and math.abs(value) < 1e15) and string.format("%.0f", value) or string.format("%.8g", value)
    App.state.calcResult = info .. " = " .. shown
    table.insert(App.state.calcHistory, 1, App.state.calcResult)
    if #App.state.calcHistory > 6 then table.remove(App.state.calcHistory) end
    return true, App.state.calcResult
end
Tracker.itemCache = nil
function Tracker.loadItemCache()
    if Tracker.itemCache then return Tracker.itemCache end
    local ok, list = pcall(GetItemInfoList)
    if not ok or type(list) ~= "table" then return nil end
    Tracker.itemCache = {}
    for _, it in ipairs(list) do
        Tracker.itemCache[#Tracker.itemCache + 1] = { id = it.id, name = it.name or "", lower = (it.name or ""):lower(),
            rarity = it.rarity, breakhit = it.breakhit, growtime = it.growtime }
    end
    return Tracker.itemCache
end
function Tracker.searchItems(query)
    query = Util.clip(query)
    if query == "" then App.state.itemResults = "Type a name or ID and press Search."; return end
    local cache = Tracker.loadItemCache()
    if not cache then App.state.itemResults = "Item definitions are not loaded yet."; return end
    local lines, id = {}, tonumber(query)
    local q = query:lower()
    for _, it in ipairs(cache) do
        if (id and it.id == id) or (not id and it.lower:find(q, 1, true)) then
            lines[#lines + 1] = string.format("%d  %s  (rarity %s, %s hits)", it.id, it.name,
                tostring(it.rarity), tostring(it.breakhit))
            if #lines >= 12 then break end
        end
    end
    App.state.itemResults = #lines > 0 and table.concat(lines, "\n") or ("No items matched \"" .. query .. "\".")
end
function World.fishTick(now)
    local f = App.state.fish
    if not f.enabled then return end
    local me = Social.self()
    if not me then return end
    local px = tonumber(me.pos and me.pos.x or me.posX)
    local py = tonumber(me.pos and me.pos.y or me.posY)
    if not px or not py then return end
    if f.state == "idle" then
        if App.owned(App.prefs.FishBait) <= 0 then
            App.alert("`4Out of bait (ID " .. App.prefs.FishBait .. "). Auto Fish stopped.")
            f.enabled = false; return
        end
        f.x = math.floor(px / 32) + (App.prefs.FishDir == 1 and 1 or -1)
        f.y = math.floor(py / 32) + 1
        f.bite = false; f.cast = f.cast + 1
        SendPacketRaw(false, { type = 3, value = App.prefs.FishBait, px = f.x, py = f.y, x = px, y = py })
        f.state, f.until_ = "waiting", now + 45000
    elseif f.state == "waiting" then
        if f.bite then
            SendPacketRaw(false, { type = 3, value = App.prefs.FishBait, px = f.x, py = f.y, x = px, y = py })
            f.caught = f.caught + 1
            f.state, f.until_ = "cooldown", now + 600
        elseif now >= f.until_ then
            f.state = "idle"
        end
    elseif f.state == "cooldown" and now >= f.until_ then
        f.state = "idle"
    end
end
Social.auto = { pending = {}, names = {}, uidStore = {}, UNITS = { wl = 1, dl = 100, bgl = 10000, black = 1000000, bl = 1000000 } }
function Social.auto.key(s) return (Util.clip(Social.plain(s)):lower()) end
function Social.auto.now() return Script.GetTime() end
function Social.auto.later(ms, fn) App.later(ms, fn) end
function Social.auto.popup(netid, button) Tracker.reply("dialog_name|popup\nnetID|" .. netid .. "|\nbuttonClicked|" .. button) end
function Social.auto.setCfg(k, v) App.settings.set(k, v) end
function Social.auto.loadUids() Social.auto.uidStore = {}; for id in tostring(App.prefs.PullBlacklist or ""):gmatch("%d+") do Social.auto.uidStore[tonumber(id)] = true end end
function Social.auto.saveUids() local l = {}; for id in pairs(Social.auto.uidStore) do l[#l + 1] = id end table.sort(l); App.settings.set("PullBlacklist", table.concat(l, ",")) end
function Social.auto.pull(netid, uid, name)
    if Social.auto.isBlocked(uid, name) then return end
    local t = Script.GetTime()
    if App.state.pullCooldown[netid] and t - App.state.pullCooldown[netid] <= 500 then return end
    App.state.pullCooldown[netid] = t
    Social.puller.remember(netid)
    Social.auto.popup(netid, "pull")
    local who = Util.displayName(name or "Player")
    Tracker.write("General", "Auto Pull -> " .. who)
    if App.prefs.WrenchPullText ~= "" then Social.speak(Social.expand(App.prefs.WrenchPullText, who)) end
end
function Social.auto.parseAmount(text)
    local t = tostring(text or ""):lower():gsub("%s+", "")
    if t == "" or t == "off" or t == "0" then return 0 end
    local num, unit = t:match("^(%d+%.?%d*)(%a*)$")
    if not num then return nil end
    local per = (unit == "") and 100 or Social.auto.UNITS[unit]
    if not per then return nil end
    local wl = math.floor(tonumber(num) * per + 0.5)
    if wl <= 0 or wl > 2000000000 then return nil end
    return wl
end
function Social.auto.fmtMin() return (App.prefs.PullMinWL or 0) > 0 and Arena.host.fmtValue(App.prefs.PullMinWL) or "off" end
function Social.auto.isBlocked(uid, name) return (uid and Social.auto.uidStore[uid]) or Social.auto.names[Social.auto.key(name)] or false end
function Social.auto.count() local n = 0; for _ in pairs(Social.auto.names) do n = n + 1 end for _ in pairs(Social.auto.uidStore) do n = n + 1 end return n end
function Social.auto.listText()
    local l = {}
    for nm in pairs(Social.auto.names) do l[#l + 1] = nm end
    for id in pairs(Social.auto.uidStore) do l[#l + 1] = "#" .. id end
    table.sort(l)
    return "Auto Pull blacklist: " .. (#l > 0 and table.concat(l, ", ") or "empty")
end
function Social.auto.loadNames()
    Social.auto.names = {}
    for nm in tostring(App.prefs.PullBlacklistNames or ""):gmatch("[^;]+") do Social.auto.names[nm] = true end
    if Social.auto.loadUids then Social.auto.loadUids() end
end
function Social.auto.persist()
    local l = {}
    for nm in pairs(Social.auto.names) do l[#l + 1] = nm end
    table.sort(l)
    Social.auto.setCfg("PullBlacklistNames", table.concat(l, ";"))
    Social.auto.saveUids()
end
function Social.auto.edit(action, arg)
    arg = Util.clip(arg)
    if arg == "" or arg:find(";", 1, true) then return false, "Give a player name or a user ID." end
    local uid = arg:match("^%d+$") and tonumber(arg)
    local set, k = Social.auto.names, Social.auto.key(arg)
    if uid then set, k = Social.auto.uidStore, uid end
    if action == "add" then set[k] = true else set[k] = nil end
    Social.auto.persist()
    return true, (action == "add" and "Auto Pull will skip " or "Auto Pull will pull again: ") .. arg
end
function Social.auto.inventoryWL(d)
    local function num(v) return tonumber((tostring(v or "0"):gsub(",", ""))) or 0 end
    local function amt(id) return num(d:match("|" .. id .. "|([%d,]+)|")) end
    local owner = Util.clip(Social.plain(d:match("add_label_with_icon|big|(.-)``'s Inventory") or ""))
    local bank = num(d:match("Blue Gem Locks in the Bank:%s*`?%$?([%d,]+)"))
    return owner, amt(11550) * 1000000 + (amt(7188) + bank) * 10000 + amt(1796) * 100 + amt(242)
end
function Social.auto.consider(netid, uid, name)
    if Social.auto.isBlocked(uid, name) then return end
    if (App.prefs.PullMinWL or 0) <= 0 then return Social.auto.pull(netid, uid, name) end
    local key = Social.auto.key(name)
    if Social.auto.pending[key] then return end
    local p = { netid = netid, uid = uid, name = name }
    Social.auto.pending[key] = p
    Social.auto.popup(netid, "viewinv")
    Social.auto.later(2500, function()
        if Social.auto.pending[key] ~= p then return end
        Social.auto.pending[key] = nil
        if App.prefs.PullUnknown then Social.auto.pull(p.netid, p.uid, p.name)
        else Tracker.write("General", "Auto Pull skipped " .. Util.displayName(p.name or "Player") .. " (balance could not be read)") end
    end)
end
function Social.auto.onInventory(d)
    if next(Social.auto.pending) == nil then return false end
    local owner, total = Social.auto.inventoryWL(d)
    local k, p = Social.auto.key(owner), nil
    if Social.auto.pending[k] then p = Social.auto.pending[k]; Social.auto.pending[k] = nil
    elseif not App.state.smodal then
        local only, n = nil, 0
        for key in pairs(Social.auto.pending) do only = key; n = n + 1 end
        if n == 1 then p = Social.auto.pending[only]; Social.auto.pending[only] = nil end
    end
    if not p then return false end
    if total >= (App.prefs.PullMinWL or 0) then Social.auto.pull(p.netid, p.uid, p.name)
    else Tracker.write("General", ("Auto Pull skipped %s (%s is below %s)"):format(Util.displayName(p.name or "Player"), Arena.host.fmtValue(total), Arena.host.fmtValue(App.prefs.PullMinWL))) end
    return true
end
function Social.handleSpawn(d)
    if d:find("type|local", 1, true) then App.state.pullSuppressUntil = Script.GetTime() + 3000; Tracker.collect.enterWorld(); return end
    if not App.prefs.AutoPull or Script.GetTime() < (App.state.pullSuppressUntil or 0) then return end
    local netid = tonumber(d:match("netID|(%d+)"))
    local name  = d:match("name|([^\n|]+)")
    local uid   = tonumber(d:match("userID|(%d+)"))
    local tx, ty = d:match("posXY|(%d+)|(%d+)")
    if not netid or not tx then return end
    tx, ty = math.floor(tonumber(tx) / 32), math.floor(tonumber(ty) / 32)
    for i = 1, 5 do
        local sx, sy = App.prefs["Pull" .. i .. "X"], App.prefs["Pull" .. i .. "Y"]
        if sx > 0 and sy > 0 and tx == sx and math.abs(ty - sy) <= 1 then
            Social.auto.consider(netid, uid, name)
            return
        end
    end
end
World.MAGPLANT_FG = 5638
function Tracker.handleMagDialog(d)
    local clean = d:gsub("`.", "")
    local name, id = clean:match("add_label_with_icon|small|([^|]+)|left|(%d+)|")
    local stock = clean:match("Stock: (%d+) items%.")
    if name and id and stock then
        local e = App.state.mag.data[id] or { name = name, stock = 0 }
        e.stock = e.stock + tonumber(stock)
        App.state.mag.data[id] = e
    end
    App.state.mag.waitUntil = 0
end
function World.startMagScan()
    local m = App.state.mag
    if m.running then App.alert("`4A Magplant scan is already running."); return end
    local okw, w = pcall(GetWorld)
    if not okw or type(w) ~= "table" or not w.width or w.width <= 0 then App.alert("`4Not in a world."); return end
    local rows = math.max(1, math.floor(16384 / w.width))
    local found = {}
    for y = 0, w.height - 1, rows do
        local ok, tiles = pcall(Client.GetTiles, 0, y, w.width, rows)
        if ok and type(tiles) == "table" then
            for _, t in ipairs(tiles) do if t.fg == World.MAGPLANT_FG then found[#found + 1] = { x = t.x, y = t.y } end end
        end
    end
    if #found == 0 then App.alert("`4No Magplants found in this world."); return end
    m.running, m.queue, m.idx, m.data, m.waitUntil = true, found, 0, {}, 0
    m.progress = "0 / " .. #found
    App.alert("Scanning " .. #found .. " Magplants...")
end
function World.magTick(now)
    local m = App.state.mag
    if not m.running or now < m.waitUntil then return end
    m.idx = m.idx + 1
    if m.idx > #m.queue then
        local list = {}
        for id, e in pairs(m.data) do list[#list + 1] = { id = id, name = e.name, stock = e.stock } end
        table.sort(list, function(a, b) return a.stock > b.stock end)
        local lines = { "Scanned " .. #m.queue .. " Magplants." }
        for _, e in ipairs(list) do
            if #lines >= 14 then lines[#lines + 1] = "..."; break end
            lines[#lines + 1] = string.format("[%s] %s (ID %s)", Util.commas(e.stock), e.name, e.id)
        end
        m.report, m.running = table.concat(lines, "\n"), false
        App.alert("Magplant scan complete.")
        return
    end
    local t = m.queue[m.idx]
    SendPacketRaw(false, { type = 3, value = 32, px = t.x, py = t.y, x = t.x * 32, y = t.y * 32 })
    m.progress = m.idx .. " / " .. #m.queue
    m.waitUntil = now + (#m.queue > 10 and 450 or 700)
end
function World.setAfk(on)
    if on and App.state.afkSince == 0 then
        App.state.afkSince = Script.GetTime()
        if App.prefs.AfkMessage ~= "" then Social.speak(App.tr(App.prefs.AfkMessage)) end
    elseif not on and App.state.afkSince ~= 0 then
        App.state.afkSince = 0
        if App.prefs.AfkBackMessage ~= "" then Social.speak(App.tr(App.prefs.AfkBackMessage)) end
    end
end
App.state.adc = { last = 0, flip = false }
function Arena.remeValue(p) if p == 19 or p == 28 or p == 0 then return 0 end return tonumber(string.sub(tostring(math.floor(p / 10) + (p % 10)), -1)) end
function Arena.qemeValue(p) if p >= 10 then return tonumber(string.sub(tostring(p), -1)) elseif p == 0 then return 1 else return p end end
function Arena.lemeValue(p)
    if p == 1 or p == 10 or p == 29 then return 1 elseif p == 0 or p == 19 or p == 28 then return 0 end
    return tonumber(string.sub(tostring(math.floor(p / 10) + (p % 10)), -1))
end
function Arena.cemeValue(p)
    if p == 0 or p == 19 or p == 28 then return 0 elseif p == 1 or p == 10 or p == 29 then return 1
    elseif p == 2 or p == 11 or p == 20 then return 2 elseif p == 3 or p == 12 or p == 21 or p == 30 then return 3 end
    return tonumber(string.sub(tostring(math.floor(p / 10) + (p % 10)), -1))
end
function Arena.lewaValue(p)
    local j = p
    if p >= 10 then j = tonumber(string.sub(tostring(p), -1)) end
    if p == 10 or p == 20 or p == 30 then j = 0
    elseif p == 19 or p == 29 or p == 9 then j = 9
    elseif p == 1 or p == 11 or p == 21 or p == 31 or p == 0 then j = 1 end
    return j
end
function World.antiDcActive() return App.prefs.AntiDC or (App.prefs.AfkAntiDC and App.state.afkSince ~= 0) end
function World.antiDcTick(now)
    if not World.antiDcActive() or now - App.state.adc.last < App.prefs.AntiDCInterval * 1000 then return end
    App.state.adc.last = now
    local me = Social.self()
    if not (me and me.pos) then return end
    App.state.adc.flip = not App.state.adc.flip
    if App.prefs.AntiDCMode == 2 then
        local px, py = World.tilePos()
        if not px or not py then return end
        local tx = px + (App.state.adc.flip and 1 or -1)
        local okf = pcall(FlyPath, tx, py, 120)
        if not okf then Tracker.write("Errors", "Anti-DC mode 2: FlyPath unavailable.") end
        App.later(900, function() pcall(FlyPath, px, py, 120) end)
    else
        SendPacketRaw(false, { type = 0, x = me.pos.x, y = me.pos.y, state = App.state.adc.flip and 16 or 0 })
    end
end
Arena.modes = { "Off", "Reme", "Qeme", "Leme", "Leme S", "Ceme", "Lewa", "All" }
Arena.readers = {
    { id = 1, name = "Reme", fn = function(p)
        local x = Arena.remeValue(p)
        if x == 0 then return x, "win", 3 elseif x == 1 then return x, "lose" end
        return x end },
    { id = 3, name = "Leme", fn = function(p)
        local x = Arena.lemeValue(p)
        if x == 1 then return x, "win", 3 elseif x == 0 then return x, "win", 4 elseif x == 2 or x == 9 then return x, "lose" end
        return x end },
    { id = 2, name = "Qeme", fn = function(p)
        local x = Arena.qemeValue(p)
        if x == 0 then return x, "win", 3 elseif x == 1 or p == 0 then return x, "lose" end
        return x end },
    { id = 6, name = "Lewa", fn = function(p)
        local x, m = Arena.lewaValue(p), App.prefs.CasinoLewaMulti
        if x == 9 then return x, "win", 3 elseif x == 0 then return x, "win", m end
        if (m == 5 and x == 1) or (m == 6 and x <= 2 and x >= 1) or (m == 7 and x >= 1 and x <= 3) or (m == 8 and x >= 1 and x <= 4) then return x, "lose" end
        return x end },
    { id = 5, name = "Ceme", fn = function(p)
        local x = Arena.cemeValue(p)
        if x == 0 then return x, "win", 4 elseif x == 1 then return x, "lose" elseif x == 2 then return x, "win", 3
        elseif x == 3 then return x, "host" end
        return x end },
}
Arena.READER_LEMES = { id = 4, name = "Leme S", fn = function(p)
    local x = Arena.lemeValue(p)
    if p == 0 then return x, "lose" elseif x == 0 then return x, "win", 5 elseif x == 1 then return x, "win", 3
    elseif x == 2 or x == 9 then return x, "lose" end
    return x end }
function Arena.readerCell(r, p, long, role)
    local x, verdict, mult = r.fn(p)
    if r.name == "Ceme" then role = nil end
    if role == "host" then
        if verdict == "win" then verdict = "hostwin" elseif verdict == "lose" and r.name == "Lewa" then verdict = "hostwin"
        elseif verdict == "lose" and x ~= 1 then verdict = nil end
    elseif role == "player" and verdict == "lose" then verdict = "autolose" end
    local label = r.name
    if r.name == "Lewa" and long then label = "Lewa x" .. App.prefs.CasinoLewaMulti end
    local tail = ""
    if verdict == "win" then tail = " `2WIN x" .. mult
    elseif verdict == "lose" then tail = " `4LOSE"
    elseif verdict == "host" then tail = " `bHOST"
    elseif verdict == "hostwin" then tail = " `2HOST AUTO WIN"
    elseif verdict == "autolose" then tail = " `4AUTO LOSE (host wins)" end
    if long then return "`9[`c" .. label .. " `w" .. x .. tail .. "`9]" end
    return "`9[`c" .. r.name .. " `w" .. x .. (verdict == "win" and " `2W" or verdict == "lose" and " `4L" or verdict == "host" and " `bH" or verdict == "hostwin" and " `2HOST W" or verdict == "autolose" and " `4AUTO L" or "") .. "`9]"
end
function Arena.activeReaders()
    local mode, list = App.prefs.CasinoMode, {}
    if mode == 7 then for _, r in ipairs(Arena.readers) do list[#list + 1] = r end
    elseif mode == 4 then list[1] = Arena.READER_LEMES
    else for _, r in ipairs(Arena.readers) do if r.id == mode then list[1] = r end end end
    return list
end
function Arena.casinoText(p, real, original, role)
    local tag = real and "`2[REAL] " or "`4[FAKE] "
    local long = App.prefs.CasinoLong
    local cells = {}
    for _, r in ipairs(Arena.activeReaders()) do cells[#cells + 1] = Arena.readerCell(r, p, long, role) end
    local body = table.concat(cells, long and " `9| " or " ")
    if role then tag = tag .. (role == "host" and "`6[HOST] " or "`c[PLAYER] ") end
    if long then
        local head = original and (original .. " ") or ("`w[`2spin `wgot `b" .. p .. "`w!] ")
        return tag .. head .. "`9>> " .. body
    end
    if App.prefs.CasinoFormat == 2 then return tag .. "`9(" .. p .. ") " .. body end
    return tag .. body .. " `9(" .. p .. ")"
end
App.state.casino = { total = 0, real = 0, fake = 0, last = {}, zero = 0, nine = 0 }
function Arena.casinoTrack(p, real)
    local c = App.state.casino
    c.total = c.total + 1
    if real then c.real = c.real + 1 else c.fake = c.fake + 1 end
    table.insert(c.last, 1, p); c.last[11] = nil
    local x = Arena.lewaValue(p)
    if x == 0 then c.zero = c.zero + 1 elseif x == 9 then c.nine = c.nine + 1 end
end
function Arena.casinoStats()
    local c = App.state.casino
    return "`9Spins`0: `c" .. c.total .. " `8(real " .. c.real .. " / fake " .. c.fake .. ")  `9Zeros`0: `c" .. c.zero .. "  `9Nines`0: `c" .. c.nine
end
function Arena.casinoLast()
    local c = App.state.casino
    return "`9Last 10`0: `c" .. (#c.last > 0 and table.concat(c.last, ", ") or "none")
end
function Arena.spinRole(netid)
    local mode = App.state.casinoRole or "player"
    local me = Social.self()
    if not me or not tonumber(netid) then return nil end
    if tonumber(netid) == me.netid then return mode end
    return mode == "host" and "player" or "host"
end
for cmd, role in pairs({ hoster = "host", player = "player" }) do
    App.command(cmd, "/" .. cmd, "Your spins count as " .. role .. ", everyone else's as the other side.", function()
        App.state.casinoRole = role
        App.alert("You are now the " .. role .. (App.prefs.CasinoMode == 0 and ". Turn on a game too, like /leme or /lewa." or ""))
    end)
end
function Arena.annotateSpin(text, netid)
    if not text:find("spun the wheel", 1, true) then return nil end
    if App.prefs.CasinoMode == 0 then
        if text == App.state.fastSpin then App.state.fastSpin = nil; return nil end
        if text:find("<", 1, true) or text:find("[FAKE", 1, true) or text:find("[REAL]", 1, true) then return nil end
        App.state.fastSpin = text
        return text
    end
    if text:find("[REAL]", 1, true) or text:find("[FAKE", 1, true) then return nil end
    local real = not (text:find("<", 1, true) or text:find("[FAKE]", 1, true))
    local n = tonumber(Social.plain(text):match("and got (%d+)"))
    if not n then return nil end
    Tracker.write("Casino", (real and "" or "[FAKE] ") .. Social.plain(text))
    Arena.casinoTrack(n, real)
    local out
    if real then out = Arena.casinoText(n, true, text, Arena.spinRole(netid))
    else out = "`4[FAKE TYPER] `w" .. text end
    if App.prefs.CasinoEcho then pcall(LogToConsole, "`c[Casino] " .. out) end
    return out
end
App.state.spamIdx, App.state.spamNextAt = 1, 0
function Social.spamList()
    local list = {}
    for part in (App.prefs.SpamTexts .. "|"):gmatch("(.-)|") do
        part = Util.clip(part)
        if part ~= "" then list[#list + 1] = part end
    end
    return list
end
function Social.setSpamList(list) App.settings.set("SpamTexts", table.concat(list, "|")); App.state.spamIdx = 1 end
function Social.setSpam(on)
    App.settings.set("SpamEnabled", on)
    if on and #Social.spamList() == 0 then
        App.settings.set("SpamEnabled", false)
        App.alert("`4Add at least one spam message first.")
        return
    end
    App.state.spamNextAt = 0
    App.state.spamIdx = 1
    App.alert("Auto-Spam is now " .. (App.prefs.SpamEnabled and "`2ON" or "`4OFF"))
end
function Social.spamTick(now)
    if not App.prefs.SpamEnabled or now < App.state.spamNextAt then return end
    local list = Social.spamList()
    if #list == 0 then App.prefs.SpamEnabled = false; return end
    if App.state.spamIdx > #list then App.state.spamIdx = 1 end
    Social.speak(list[App.state.spamIdx])
    App.state.spamIdx = App.state.spamIdx + 1
    App.state.spamNextAt = now + App.prefs.SpamInterval
end
App.state.sb  = { running = false, count = 0, nextAt = 0, startedAt = 0 }
App.state.sdb = { running = false, count = 0, nextAt = 0 }
Social.MEGAPHONE_ID = 2480
Megaphone = (function()
local TAG        = "#ShiftSB"
local DELAY      = 180
local MAX_LEN    = 100
local WEBHOOK    = ""
local MAX_TRIES  = 30
local RETRY_SEC  = 8
local MAX_QUEUE  = 20
local queue = {}
local running, copySign = false, false
local total, sent, nextAt, lastSentAt = 0, 0, 0, 0
local world, lastMsg = "", ""
local home = nil
local totGems, totBgems, lastWasB = 0, 0, false
local reconnects = 0
local nickPending = false
local baseName = nil
local function say(text, delay)
  local line = "`c[ShiftSB]: `o" .. text
  LogToConsole(line)
  local ok, me = pcall(GetLocal)
  if ok and me and me.netid and me.netid ~= -1 then
    SendVariantList({[0] = "OnTalkBubble", [1] = me.netid, [2] = line}, -1, delay or 0)
  end
end
local function value(id)
  local c = UI.Get(id)
  return c and tostring(c.value or "") or ""
end
local function flag(id)
  local c = UI.Get(id)
  return c ~= nil and (c.value == true or c.value == 1)
end
local function strip(s) return (tostring(s):gsub("`.", "")) end
local function jesc(s)
  s = tostring(s):gsub("\\", "\\\\"):gsub('"', '\\"'):gsub("%c", " ")
  return s
end
local function fmtGems(g)
  if g >= 1000000 then return string.format("%.1fM", g / 1000000)
  elseif g >= 1000 then return string.format("%.1fk", g / 1000) end
  return tostring(g)
end
local function status(t) UI.Set("xsb_status", {text = t}) end
local function firstWord(name)
  local n = strip(name):gsub("[Dd]r%.", ""):gsub("@", "")
                       :gsub("[Oo][Ff] [Ll]egend", "")
                       :gsub("%[[Bb][Oo][Oo][Ss][Tt]%]", "")
                       :gsub("%[[Ee][Ll][Ii][Tt][Ee]%]", "")
  return n:match("%S+") or n
end
local function hookUrl()
  local url = value("xsb_hook"):match("^%s*(.-)%s*$")
  if url:find("^https://discord%.com/api/webhooks/")
     or url:find("^https://discordapp%.com/api/webhooks/") then
    return url
  end
  return nil
end
local function enqueue(item)
  if value("xsb_hook") == "" then return end
  if #queue >= MAX_QUEUE then table.remove(queue, 1) end
  queue[#queue + 1] = item
end
local function post(text) enqueue({text = text}) end
local function postSB()
  local me = GetLocal()
  local gems = lastWasB and totBgems or totGems
  enqueue({
    sb = true,
    player = firstWord(me and me.name or "?"),
    gems = fmtGems(gems) .. (lastWasB and " Bgems" or " Gems"),
    world = world, sent = sent, total = total, msg = lastMsg,
    eta = math.max(0, (total - sent) * DELAY),
  })
end
local function field(name, val, inline)
  return string.format('{"name":"%s","value":"%s","inline":%s}',
    jesc(name), jesc(val), inline and "true" or "false")
end
local function flush()
  if #queue == 0 then return end
  local url = hookUrl()
  local item = table.remove(queue, 1)
  if not url then say("`4That is not a Discord webhook link") return end
  local id = value("xsb_discord"):match("%d+")
  local mention = id and ("<@" .. id .. ">") or ""
  local allowed = id and ('{"users":["' .. id .. '"]}') or '{"parse":[]}'
  local body
  if item.sb then
    local fields = table.concat({
      field("Player", item.player .. (id and ("\n" .. mention) or ""), false),
      field("Total gems", item.gems, true),
      field("World", item.world, true),
      field("Broadcast", item.sent .. " / " .. item.total, true),
      field("Text", strip(item.msg), false),
      field("ETA", (item.eta // 60) .. " min " .. (item.eta % 60) .. " sec", false),
    }, ",")
    body = '{"username":"ShiftProxy SB","allowed_mentions":' .. allowed ..
      ',"embeds":[{"title":"Super Broadcast","color":14177041,"fields":[' .. fields .. ']}]}'
  else
    body = '{"username":"ShiftProxy SB","content":"' .. jesc(strip(item.text)) ..
      '","allowed_mentions":{"parse":[]}}'
  end
  local r = MakeRequest(url, "POST", {["Content-Type"] = "application/json"}, body, 5000)
  if r.error or (r.status and (r.status < 200 or r.status >= 300)) then
    say("`4Webhook failed (" .. tostring(r.status) .. ")")
  end
end
local function curWorld()
  local ok, w = pcall(GetWorld)
  if ok and type(w) == "table" and w.name and w.name ~= "" then return w.name end
  return nil
end
local function inTarget()
  local n = curWorld()
  if not n or world == "" or n:upper() ~= world:upper() then return false end
  local ok, me = pcall(GetLocal)
  return ok and me ~= nil and me.netid ~= nil and me.netid ~= -1
end
local function myTile()
  local ok, me = pcall(GetLocal)
  if not ok or not me or not me.pos then return nil end
  return math.floor(me.pos.x / 32), math.floor(me.pos.y / 32)
end
local function atHome()
  local x, y = myTile()
  return x and home and math.abs(x - home.x) <= 1 and math.abs(y - home.y) <= 1
end
local function goBack()
  if not home then return end
  for _ = 1, 6 do
    if not running or atHome() then return end
    pcall(FlyPath, home.x, home.y, 240)
    for _ = 1, 12 do
      Sleep(250)
      if not running or atHome() then return end
    end
  end
end
local function applyNick()
  if not baseName then return end
  local cmd
  if flag("xsb_nickmod") then cmd = "/nick `#@" .. baseName .. "`9[" .. world .. "]"
  elseif flag("xsb_nickmvp") then cmd = "/nick " .. baseName .. "x" .. world end
  if cmd then
    SendPacket(2, "action|input\n|text|" .. cmd)
    Sleep(1600)
  end
end
local function finish(text, warp)
  if not running then return end
  running = false
  local msg = text .. " (" .. sent .. "/" .. total .. ")"
  status(msg)
  say("`2" .. msg)
  post(msg .. " in " .. world .. " | gems " .. fmtGems(totGems) .. ", bgems " .. fmtGems(totBgems))
  local dest = value("xsb_wdone"):match("^%s*(.-)%s*$")
  if warp and dest ~= "" then
    SendPacket(2, "action|input\n|text|/warp " .. dest)
  end
end
local function stop(why, verbose)
  if not running then if verbose then say("`cSB is not running.") end return end
  finish(why or "SB stopped", false)
end
local function build()
  local m = value("xsb_msg"):gsub("[\r\n|]", " ")
  m = m:gsub("#[Ss][Hh][Ii][Ff][Tt][Pp][Rr][Oo][Xx][Yy]", "")
  m = m:match("^%s*(.-)%s*$")
  if m == "" then return nil end
  local room = MAX_LEN - #TAG - 1
  if #m > room then
    m = m:sub(1, room)
    m = m:match("^(.*)%s%S*$") or m
    m = m:gsub("%(%w*$", "")
    m = m:match("^%s*(.-)%s*$")
  end
  return m .. " " .. TAG
end
local function start()
  if running then say("`cSB is already running."); return end
  local n = math.floor(tonumber(value("xsb_amount")) or 0)
  if n <= 0 then status("Amount must be above 0"); say("`4Amount must be above 0"); return end
  if not build() then status("Message is empty"); say("`4SB message is empty. Type one in the menu or the SB window."); return end
  local name = curWorld()
  if not name then status("Join a world first"); say("`4Join a world first."); return end
  world = name
  local x, y = myTile()
  home = x and {x = x, y = y} or nil
  if not baseName then baseName = firstWord(GetLocal().name) end
  total, sent, nextAt, lastSentAt = n, 0, 0, 0
  totGems, totBgems, reconnects = 0, 0, 0
  running = true
  say("`2Super Broadcast started `oin `w" .. world)
  post("SB started in " .. world .. ". Amount: " .. n)
  say("`9Amount: `w" .. n .. " `9Duration: `w" .. ((n - 1) * DELAY // 60) .. " min", 1500)
end
local function reconnect()
  if inTarget() then return true end
  if not flag("xsb_autorec") then stop("Disconnected, SB stopped") return false end
  post("Lost connection to " .. world .. ", reconnecting...")
  for i = 1, MAX_TRIES do
    if not running then return false end
    status(string.format("Reconnecting %d/%d to %s", i, MAX_TRIES, world))
    if not inTarget() then
      SendPacket(3, "action|join_request\nname|" .. world .. "|\ninvitedWorld|0")
      for _ = 1, 32 do
        Sleep(250)
        if inTarget() then break end
      end
    end
    if inTarget() then
      Sleep(1500)
      goBack()
      reconnects = reconnects + 1
      say("`2Reconnected to `w" .. world)
      post("Reconnected to " .. world .. " (#" .. reconnects .. ")")
      nextAt = math.max(nextAt, os.time() + 2)
      nickPending = true
      return true
    end
    for _ = 1, RETRY_SEC * 4 do
      if not running then return false end
      Sleep(250)
      if inTarget() then break end
    end
  end
  stop("Reconnect failed, SB stopped")
  return false
end
local function sendSB()
  if not reconnect() then return end
  lastMsg = build()
  if not lastMsg then stop("Message is empty") return end
  sent = sent + 1
  nextAt = os.time() + DELAY
  lastSentAt = os.time()
  say("`eSending SB `w" .. sent .. "/" .. total)
  LogToConsole("[ShiftSB] sending: /sb " .. lastMsg)
  SendPacket(2, "action|input\n|text|/sb " .. lastMsg)
  say("`9Remaining: `w" .. (total - sent), 1500)
  postSB()
end
local function tick()
  if nickPending then nickPending = false applyNick() end
  if not running then return end
  if not inTarget() then
    if not reconnect() then return end
  end
  if sent >= total then
    if os.time() >= lastSentAt + 10 then finish("All SBs sent", true) end
    return
  end
  local left = math.max(0, nextAt - os.time())
  if left == 0 then
    sendSB()
  else
    local rem = (total - sent) * DELAY
    status(string.format("Sent %d/%d | next %d:%02d | ETA %dm | Gems %s%s",
      sent, total, left // 60, left % 60, rem // 60,
      fmtGems(totGems), totBgems > 0 and (" + " .. fmtGems(totBgems) .. " Bgems") or ""))
  end
end
local function setCopy(on)
  copySign = on
  UI.Set("xsb_copy", {text = on and "Copy Sign: waiting, wrench a sign" or "Copy Sign"})
end
local function build_ui()
UI.Window("xsb_win", {title = "ShiftProxy | Auto SB v2", width = 400, height = 560})
UI.Text("xsb_l1", {parent = "xsb_win", text = "SB message"})
UI.Input("xsb_msg", {parent = "xsb_win", value = ""})
UI.Button("xsb_copy", {parent = "xsb_win", text = "Copy Sign"})
UI.Text("xsb_l2", {parent = "xsb_win", text = "Amount of SBs (1 every 3 min)"})
UI.Input("xsb_amount", {parent = "xsb_win", value = "20"})
UI.Text("xsb_l4", {parent = "xsb_win", text = "World to warp to when done (optional)"})
UI.Input("xsb_wdone", {parent = "xsb_win", value = ""})
UI.Checkbox("xsb_autorec", {parent = "xsb_win", text = "Auto reconnect + walk back", value = true})
UI.Checkbox("xsb_nickmod", {parent = "xsb_win", text = "Auto nick (Mod style)", value = false})
UI.Checkbox("xsb_nickmvp", {parent = "xsb_win", text = "Auto nick (MVP style)", value = false})
UI.Text("xsb_l3", {parent = "xsb_win", text = "Discord webhook (optional)"})
UI.Input("xsb_hook", {parent = "xsb_win", value = WEBHOOK})
UI.Text("xsb_l5", {parent = "xsb_win", text = "Discord ID to ping (optional)"})
UI.Input("xsb_discord", {parent = "xsb_win", value = ""})
UI.Button("xsb_test", {parent = "xsb_win", text = "TEST WEBHOOK"})
UI.Button("xsb_start", {parent = "xsb_win", text = "START"})
UI.Button("xsb_stop", {parent = "xsb_win", text = "STOP"})
UI.Button("xsb_hide", {parent = "xsb_win", text = "HIDE (/sbui to show)"})
UI.Text("xsb_status", {parent = "xsb_win", text = "Idle | " .. TAG .. " is added automatically"})
end
Script.On("OnUI", "shiftsb_ui", function(id, event, val)
  if event == "click" then
    if id == "xsb_start" then start()
    elseif id == "xsb_stop" then stop()
    elseif id == "xsb_test" then post("ShiftProxy webhook works")
    elseif id == "xsb_copy" then setCopy(not copySign)
    elseif id == "xsb_hide" then UI.Set("xsb_win", {visible = false}) end
  elseif event == "change" then
    local on = (val == 1 or val == true)
    if id == "xsb_nickmod" and on then UI.Set("xsb_nickmvp", {value = false}) end
    if id == "xsb_nickmvp" and on then UI.Set("xsb_nickmod", {value = false}) end
    if (id == "xsb_nickmod" or id == "xsb_nickmvp") and on and curWorld() then
      if not baseName then baseName = firstWord(GetLocal().name) end
      if world == "" then world = curWorld() end
      nickPending = true
    end
  end
end)
AddHook("OnVariant", "shiftsb_watch", function(v)
  if copySign and v[0] == "OnDialogRequest" then
    local d = tostring(v[1])
    local sign = d:match("add_text_input|display_text|[^|\n]*|([^|\n]*)|") or Tracker.signDialogText(d)
    if sign then
      UI.Set("xsb_msg", {value = sign})
      setCopy(false)
      say("`2Sign text copied: `w" .. sign)
      return true
    end
  elseif running and v[0] == "OnConsoleMessage" then
    local m = tostring(v[1])
    if m:find("have a pending one", 1, true) and sent > 0 then
      sent = sent - 1
      nextAt = os.time() + 30
      say("`4SB pending, retrying in 30s")
    elseif m:find("annoy with broadcasts again", 1, true) then
      if sent < total and nextAt > os.time() then nextAt = os.time() end
    elseif m:find("sent", 1, true) and m:find("Gems", 1, true) then
      local b = m:match("([%d,]+) Black Gems")
      if b then
        totBgems = totBgems + (tonumber((b:gsub(",", ""))) or 0)
        lastWasB = true
      else
        local g = m:match("([%d,]+) Gems")
        totGems = totGems + (tonumber(((g or "0"):gsub(",", ""))) or 0)
        lastWasB = false
      end
    end
  end
  return false
end)
local function open()
  if not UI.Get("xsb_win") then build_ui() end
  UI.Set("xsb_win", {visible = true})
end
return {
  open = open,
  start = function() open() start() end,
  stop = function(verbose) stop(nil, verbose) end,
  copy = function() open() setCopy(not copySign) end,
  reset = function() sent = 0; say("`2SB counter reset") end,
  begin = function(msg, amount)
    open()
    if msg and msg ~= "" then UI.Set("xsb_msg", {value = msg}) end
    if amount and tonumber(amount) then UI.Set("xsb_amount", {value = tostring(math.floor(tonumber(amount)))}) end
    start()
  end,
  isRunning = function() return running end,
  loop = function() tick() flush() end,
}
end)()
function Social.startSDB(reset)
    local sdb = App.state.sdb
    if Util.clip(App.prefs.SDBLine1 .. App.prefs.SDBLine2 .. App.prefs.SDBLine3) == "" then App.alert("`4Enter at least one SDB line first."); return end
    if reset or sdb.count >= App.prefs.SDBMax then sdb.count = 0 end
    sdb.running, sdb.nextAt = true, 0
    App.alert(string.format("Super Duper Broadcast `2started`w: %d to send.", App.prefs.SDBMax - sdb.count))
end
function Social.stopSDB() if App.state.sdb.running then App.state.sdb.running = false; App.alert("Super Duper Broadcast `4stopped") end end
function Social.resetSDB() App.state.sdb.count = 0 end
function Social.broadcastTick(now)
    local sdb = App.state.sdb
    if sdb.running and now >= sdb.nextAt then
        if App.owned(Social.MEGAPHONE_ID) <= 0 then
            sdb.running = false
            App.alert("`4You have no Megaphone. SDB stopped.")
            return
        end
        Tracker.reply("dialog_name|megaphone\nline|" .. App.prefs.SDBLine1 .. "\nline2|" .. App.prefs.SDBLine2 .. "\nline3|" .. App.prefs.SDBLine3)
        sdb.count = sdb.count + 1
        App.alert(string.format("SDB sent `2%d`w/`4%d", sdb.count, App.prefs.SDBMax))
        if sdb.count >= App.prefs.SDBMax then sdb.running = false; App.alert("`2Super Duper Broadcast finished."); return end
        local minutes = (App.prefs.SDBExtraTimer == 0) and 3 or (5 + App.prefs.SDBExtraTimer)
        sdb.nextAt = now + minutes * 60000 - 6000
    end
end
Arena.BTK_BLACK, Arena.BTK_BLUE, Arena.BTK_DL, Arena.BTK_WL = 11550, 7188, 1796, 242
Arena.CHAND_ID = 340
function Arena.btkP(prefix) return { x = App.prefs[prefix .. "X"], y = App.prefs[prefix .. "Y"] } end
function Arena.btkList(key)
    local t = {}
    for x, y in tostring(App.prefs[key] or ""):gmatch("(%d+),(%d+)") do t[#t + 1] = { x = tonumber(x), y = tonumber(y) } end
    return t
end
function Arena.host.listAdd(key, max, label, x, y)
    local list = Arena.btkList(key)
    if max == 1 then list = {} end
    if #list >= max then App.alert("`c" .. label .. " already has " .. max .. " tile(s). Clear it first."); return end
    for _, t in ipairs(list) do if t.x == x and t.y == y then App.alert("`cThat tile is already in " .. label .. "."); return end end
    list[#list + 1] = { x = x, y = y }
    local parts = {}
    for _, t in ipairs(list) do parts[#parts + 1] = t.x .. "," .. t.y end
    App.settings.set(key, table.concat(parts, ";"))
    if not App.state.btk.world then App.state.btk.world = Arena.host.currentWorld() end
    Arena.host.saveWorld()
    App.alert(label .. " tile " .. #list .. "/" .. max .. " set to (" .. x .. ", " .. y .. ")")
end
function Arena.host.listClear(key, label) App.settings.set(key, ""); Arena.host.saveWorld(); App.alert(label .. " tiles cleared.") end
function Arena.btkAddBreak(side)
    local x, y = World.tilePosAny()
    if not x then App.alert("`cYou are not in a world."); return end
    local max = (App.prefs.BTKChandTiles == 1) and 1 or 3
    Arena.host.listAdd("BTKBreak" .. side .. "List", max, "Break P" .. side, x, y)
end
function Arena.btkClearBreak(side) Arena.host.listClear("BTKBreak" .. side .. "List", "Break P" .. side) end
function Arena.btkListText(key)
    local parts = {}
    for _, t in ipairs(Arena.btkList(key)) do parts[#parts + 1] = "(" .. t.x .. "," .. t.y .. ")" end
    return #parts == 0 and "none" or table.concat(parts, " ")
end
function Arena.btkPositions()
    local function tiles(key, legacy)
        local l = Arena.btkList(key)
        if #l == 0 and (App.prefs[legacy .. "X"] or 0) > 0 and (App.prefs[legacy .. "Y"] or 0) > 0 then l = { { x = App.prefs[legacy .. "X"], y = App.prefs[legacy .. "Y"] } } end
        for i = #l, (key == "BTKTaxList" and 3 or 1) + 1, -1 do l[i] = nil end
        return l
    end
    return {
        b1 = tiles("BTKBet1List", "BTKBet1"),
        b2 = tiles("BTKBet2List", "BTKBet2"),
        p1 = Arena.btkList("BTKBreak1List"),
        p2 = Arena.btkList("BTKBreak2List"),
        tax = tiles("BTKTaxList", "BTKTax"),
        center = Arena.btkP("BTKCenter"),
    }
end
function Arena.btkSetHere(label)
    local x, y = World.tilePosAny()
    if not x then App.alert("`cYou are not in a world."); return end
    local bs = label:match("^Bet P(%d)$")
    if bs then Arena.host.listAdd("BTKBet" .. bs .. "List", 1, label, x, y); return end
    if label == "Tax Tile" then Arena.host.listAdd("BTKTaxList", 3, label, x, y); return end
    for _, e in ipairs(Arena.BTK_POS) do
        if e[1] == label then App.settings.set(e[2] .. "X", x); App.settings.set(e[2] .. "Y", y) end
    end
    Arena.host.saveWorld()
    App.alert(label .. " set to (" .. x .. ", " .. y .. ")")
end
function Arena.host.worldLog(text) Tracker.write("Casino", "[" .. (App.prefs.BTKMode == 2 and "BJ" or "BTK") .. "] " .. tostring(text)) end
function Arena.host.logEvent(text) Tracker.write("General", "[" .. (App.prefs.BTKMode == 2 and "BJ" or "BTK") .. "] " .. tostring(text)) end
function Arena.breakTiles(i)
    local p = Arena.btkPositions()
    local list = (i == 1) and p.p1 or p.p2
    if App.prefs.BTKMode == 2 or App.prefs.BTKChandTiles == 1 then
        return list[1] and { list[1] } or {}
    end
    local out = {}
    for k = 1, math.min(#list, 3) do out[k] = list[k] end
    return out
end
function Arena.host.chandMaxPerTile()
    if App.prefs.BTKMode == 2 then return 3 end
    return (App.prefs.BTKChandTiles == 1) and 3 or 1
end
function Arena.chandTileEmpty(t)
    local ok, tile = pcall(GetTile, t.x, t.y)
    return ok and type(tile) == "table" and (tile.fg or 0) == 0
end
function Arena.host.confirmChands(tiles, ms)
    return function()
        return { untilFn = function()
            for _, t in ipairs(tiles) do if Arena.chandTileEmpty(t) then return false end end
            return true
        end, timeout = ms or 1800, poll = 30, after = 0,
        finish = function()
            for _, t in ipairs(tiles) do
                if not Arena.chandTileEmpty(t) then
                    Tracker.write("Errors", string.format("Chandelier not confirmed empty at (%d,%d)", t.x, t.y))
                end
            end
        end }
    end
end
function Arena.chandBroken(t)
    local ok, tile = pcall(GetTile, t.x, t.y)
    return ok and type(tile) == "table" and (tile.fg or 0) ~= Arena.CHAND_ID
end
function Arena.chandStop(msg)
    local ch = App.state.btk.ch
    ch.active, ch.busy = false, false
    ch.status = msg or "Stopped"
    if msg then App.alert("Chandeliers: " .. msg) end
end
function Arena.chandTick(gen)
    local ch = App.state.btk.ch
    if not ch.active or gen ~= ch.gen then return end
    local now = Script.GetTime()
    local max = Arena.host.chandMaxPerTile()
    local nextTile, finished = nil, true
    for _, t in ipairs(ch.tiles) do
        if t.placed then
            if not Arena.chandTileEmpty(t) then
                t.seen, t.fails = true, 0
            elseif now - t.at > 1800 then
                t.placed = false
                if t.seen then
                    Arena.host.worldLog(string.format("Chandelier broken at (%d,%d) %d/%d", t.x, t.y, t.n, max))
                else
                    t.n = math.max(0, t.n - 1)
                    t.fails = (t.fails or 0) + 1
                    if t.fails >= 3 then
                        Arena.chandStop(string.format("could not place at (%d,%d). Check range and backpack chandeliers.", t.x, t.y))
                        return
                    end
                end
            end
        end
        if not t.placed and t.n < max and not nextTile then nextTile = t end
        if t.placed or t.n < max then finished = false end
    end
    if finished then ch.done = true; Arena.chandStop("all " .. max .. " placements used on every tile"); return end
    if nextTile and not ch.busy and not App.state.btk.busy and Arena.chandTileEmpty(nextTile) then
        if App.owned(Arena.CHAND_ID) <= 0 then Arena.chandStop("no chandeliers left in your inventory."); return end
        ch.busy = true
        local t = nextTile
        ch.status = string.format("Placing (%d,%d) %d/%d", t.x, t.y, t.n + 1, max)
        World.runSeq({
            Arena.host.centerStep(),
            function()
                SendPacketRaw(false, { type = 3, value = Arena.CHAND_ID, px = t.x, py = t.y, x = t.x * 32, y = t.y * 32 })
                t.n, t.placed, t.at, t.seen = t.n + 1, true, Script.GetTime(), false
                App.alert("Chandelier placed " .. t.n .. "/" .. max)
                Arena.host.worldLog(string.format("Chandelier placed at (%d,%d) %d/%d", t.x, t.y, t.n, max))
                return 100
            end,
        }, function() ch.busy = false end)
    end
    App.later(100, function() Arena.chandTick(gen) end)
end
function Arena.chandStart()
    local ch = App.state.btk.ch
    if ch.active then App.alert("`cChandelier manager is already running."); return end
    ch.tiles = {}
    for side = 1, 2 do
        for _, t in ipairs(Arena.breakTiles(side)) do
            local entry = { x = t.x, y = t.y, n = 0, placed = false, at = 0, seen = false, fails = 0 }
            if not Arena.chandTileEmpty(entry) then entry.n, entry.placed, entry.at, entry.seen = 1, true, Script.GetTime(), true end
            ch.tiles[#ch.tiles + 1] = entry
        end
    end
    if #ch.tiles == 0 then App.alert("`cSelect at least one break tile first."); return end
    ch.gen = ch.gen + 1
    local gen = ch.gen
    ch.active, ch.busy, ch.done, ch.status = true, false, false, "Watching " .. #ch.tiles .. " tile(s)"
    App.alert("Chandelier manager started on " .. #ch.tiles .. " tile(s) (" .. Arena.host.chandMaxPerTile() .. "x each)")
    App.later(150, function() Arena.chandTick(gen) end)
end
function Arena.chandText()
    local ch = App.state.btk.ch
    local max = Arena.host.chandMaxPerTile()
    local parts = {}
    for _, t in ipairs(ch.tiles) do parts[#parts + 1] = string.format("(%d,%d) %d/%d%s", t.x, t.y, t.n, max, t.placed and "" or " broken") end
    return ch.status .. (#parts > 0 and ("\n" .. table.concat(parts, "  ")) or "")
end
function World.runSeq(steps, onDone)
    local i = 0
    local epoch = Arena.host.epoch or 0
    local finished = false
    local function finish(stopped)
        if finished then return end
        finished = true
        if onDone then
            local okd, err = pcall(onDone, stopped)
            if not okd then Tracker.write("Errors", "Seq onDone failed: " .. tostring(err)) end
        end
    end
    local function nextStep()
        if finished then return end
        if (Arena.host.epoch or 0) ~= epoch then finish(true); return end
        i = i + 1
        if i > #steps then finish(false); return end
        local ok, wait = pcall(steps[i])
        if not ok then Tracker.write("Errors", "BTK step failed: " .. tostring(wait)); App.alert("`cA BTK step failed, check the log."); wait = "stop" end
        if wait == "stop" then finish(true); return end
        if type(wait) == "table" and wait.insert then
            for k, st in ipairs(wait.insert) do table.insert(steps, i + k, st) end
            wait = wait.after or 0
        end
        if type(wait) == "table" and wait.untilFn then
            local deadline = Script.GetTime() + (wait.timeout or 6000)
            local function poll()
                if finished then return end
                local okp, done = pcall(wait.untilFn)
                if (Arena.host.epoch or 0) ~= epoch then finish(true); return end
                if (okp and done) or Script.GetTime() >= deadline then
                    if wait.finish then pcall(wait.finish) end
                    App.later(wait.after or 10, nextStep)
                else App.later(wait.poll or 20, poll) end
            end
            App.later(wait.poll or 20, poll)
        else
            App.later(tonumber(wait) or 40, nextStep)
        end
    end
    App.later(0, nextStep)
end
function World.snapTo(x, y, state)
    local me = Social.self()
    pcall(SetLocalPos, x * 32, y * 32)
    SendPacketRaw(false, { type = 0, netid = me and me.netid or 0, x = x * 32, y = y * 32, px = -1, py = -1, state = state or 0, extrasize = 0 })
end
function World.goTo(x, y)
    local px, py = World.tilePos()
    if px == x and py == y then return 0 end
    World.snapTo(x, y)
    return { untilFn = function() local qx, qy = World.tilePos(); return qx == x and qy == y end,
        timeout = 1200, after = 40,
        finish = function() local qx, qy = World.tilePos(); if qx ~= x or qy ~= y then World.snapTo(x, y) end end }
end
function World.objectsList()
    local now = Script.GetTime()
    if World.objCache and now - World.objAt < 40 and now >= World.objAt then return World.objCache end
    local ok, o = pcall(Client.GetObjects)
    World.objCache, World.objAt = ok and type(o) == "table" and o or {}, now
    return World.objCache
end
function World.objTile(o) return math.floor(o.pos.x / 32), math.floor(o.pos.y / 32) end
Arena.host.PRESETS = {}
Arena.host.KEYS = {
    "BTKCenterX", "BTKCenterY", "BTKSpot1X", "BTKSpot1Y", "BTKSpot2X", "BTKSpot2Y",
    "BTKBet1List", "BTKBet2List", "BTKBreak1List", "BTKBreak2List", "BTKTaxList",
}
App.state.btkWorlds = {}
App.state.btk.setup = { active = false, step = 0 }
function Arena.host.worldKey(name)
    name = Util.clip(tostring(name or "")):upper()
    return name ~= "" and name or nil
end
function Arena.host.rawWorld()
    local ok, w = pcall(GetWorld)
    return ok and type(w) == "table" and Arena.host.worldKey(w.name) or nil
end
function Arena.host.currentWorld() return Arena.host.rawWorld() end
function Arena.host.ptsToText(pts)
    local parts = {}
    for _, t in ipairs(pts or {}) do parts[#parts + 1] = tostring(t[1]) .. "," .. tostring(t[2]) end
    return table.concat(parts, ";")
end
function Arena.host.snapshot()
    local snap = {}
    for _, k in ipairs(Arena.host.KEYS) do snap[k] = App.prefs[k] end
    return snap
end
function Arena.host.restore(snap)
    for _, k in ipairs(Arena.host.KEYS) do App.settings.set(k, snap and snap[k] or App.defaults[k][1]) end
end
function Arena.host.saveWorld()
    if not App.state.btk.world then App.state.btk.world = Arena.host.currentWorld() end
    local key = App.state.btk.world
    if key then App.state.btkWorlds[key] = Arena.host.snapshot() end
end
function Arena.host.loadWorld(key)
    App.state.btk.world = key
    Arena.host.restore(nil)
    if not key then return nil end
    if App.state.btkWorlds[key] then Arena.host.restore(App.state.btkWorlds[key]); return "saved" end
    local pre = Arena.host.PRESETS[key]
    if pre then
        if pre.center then App.settings.set("BTKCenterX", pre.center[1]); App.settings.set("BTKCenterY", pre.center[2]) end
        App.settings.set("BTKBet1List", Arena.host.ptsToText(pre.b1)); App.settings.set("BTKBet2List", Arena.host.ptsToText(pre.b2))
        App.settings.set("BTKBreak1List", Arena.host.ptsToText(pre.p1)); App.settings.set("BTKBreak2List", Arena.host.ptsToText(pre.p2))
        App.settings.set("BTKTaxList", Arena.host.ptsToText(pre.tax))
        for i = 1, 2 do
            local sp = pre["spot" .. i]
            if sp then App.settings.set("BTKSpot" .. i .. "X", sp[1]); App.settings.set("BTKSpot" .. i .. "Y", sp[2]) end
        end
        Arena.host.saveWorld()
        return "preset"
    end
    return nil
end
function Arena.host.layoutReady()
    local p = Arena.btkPositions()
    return p.center.x > 0 and #p.b1 > 0 and #p.b2 > 0 and #p.p1 > 0 and #p.p2 > 0
end
function Arena.host.onWorld(name)
    local b = App.state.btk
    Arena.host.epoch = (Arena.host.epoch or 0) + 1
    App.state.cmdBusy, App.state.cmdBusyAt = false, nil
    if b.auto.on then Arena.host.autoStop("`cWorld changed, auto host stopped.") end
    if b.ch.active then Arena.chandStop() end
    b.ch.busy = false
    if b.setup.active then b.setup.active = false end
    Arena.host.fly(false)
    b.p1, b.p2, b.total, b.tax, b.prize, b.winner, b.n1, b.n2 = 0, 0, 0, 0, 0, nil, nil, nil
    b.m, b.seats = nil, {}
    if Gems then Gems.last, Gems.announced, Gems.changedAt = {}, {}, {} end
    local key = Arena.host.worldKey(name) or Arena.host.currentWorld()
    local how = Arena.host.loadWorld(key)
    if key and App.state.authorized then
        if how then App.alert("BTK/BJ layout loaded for " .. key .. (how == "preset" and " (preset)" or ""))
        else Tracker.write("General", "No BTK/BJ layout saved for " .. key .. " yet. Use /btksetup.") end
    end
end
Arena.host.STEPS = {
    { id = "center", text = "stand on your HOST CENTER tile, then punch ANY block" },
    { id = "b1",     text = "punch the P1 BET tiles (max 1)",   key = "BTKBet1List",   max = 1, label = "Bet P1" },
    { id = "b2",     text = "punch the P2 BET tiles (max 1)",   key = "BTKBet2List",   max = 1, label = "Bet P2" },
    { id = "p1",     text = "punch the P1 BREAK tile(s)",       key = "BTKBreak1List", dynamicMax = true, label = "Break P1" },
    { id = "p2",     text = "punch the P2 BREAK tile(s)",       key = "BTKBreak2List", dynamicMax = true, label = "Break P2" },
    { id = "tax",    text = "punch the TAX tiles (max 3)",      key = "BTKTaxList",    max = 3, label = "Tax Tile", optional = true },
    { id = "spot1",  text = "punch P1 PULL SPOT (for Full Auto)", optional = true },
    { id = "spot2",  text = "punch P2 PULL SPOT (for Full Auto)", optional = true },
}
function Arena.host.stepMax(s)
    if s.dynamicMax then return (App.prefs.BTKChandTiles == 1) and 1 or 3 end
    return s.max or 1
end
function Arena.host.setupText()
    local st = App.state.btk.setup
    local head = "World: " .. tostring(App.state.btk.world or "none") .. (Arena.host.layoutReady() and "   layout ready" or "   layout incomplete")
    if not st.active then return head end
    local s = Arena.host.STEPS[st.step]
    local mtxt = s.dynamicMax and (" (max " .. Arena.host.stepMax(s) .. ")") or ""
    return head .. string.format("\nSETUP %d/%d: %s%s%s", st.step, #Arena.host.STEPS, s.text, mtxt, s.optional and " (/btknext to skip)" or "")
end
function Arena.host.setupPrompt()
    local st = App.state.btk.setup
    local s = Arena.host.STEPS[st.step]
    local mtxt = s.dynamicMax and (" (max " .. Arena.host.stepMax(s) .. ")") or ""
    App.alert(string.format("Setup %d/%d: %s%s", st.step, #Arena.host.STEPS, s.text, mtxt))
    if s.key then App.print("`wDone with this step? Type `b/btknext `w(or press Next). Cancel with `b/btkcancel`w.")
    elseif s.optional then App.print("`wNot needed? Type `b/btknext `wto skip.") end
end
function Arena.host.setupStart()
    local st, b = App.state.btk.setup, App.state.btk
    if st.active then App.alert("`cSetup is already running. Use /btknext or /btkcancel."); return end
    if b.busy or b.auto.on then App.alert("`cStop the auto host / wait for the running action first."); return end
    local key = Arena.host.currentWorld()
    if not key then App.alert("`cJoin a world first."); return end
    if b.world ~= key then Arena.host.loadWorld(key) end
    st.active, st.step, st.backup, st.lastX, st.lastY, st.lastAt = true, 1, Arena.host.snapshot(), nil, nil, 0
    Arena.host.restore(nil)
    App.alert("Guided setup for " .. key .. ". Punches only select tiles, nothing breaks.")
    Arena.host.setupPrompt()
end
function Arena.host.setupFinish()
    local st = App.state.btk.setup
    st.active = false
    Arena.host.saveWorld()
    App.alert("Setup done for " .. tostring(App.state.btk.world) .. (Arena.host.layoutReady() and ". Ready to host." or ". Still incomplete."))
    local function spt(x, y) return (x > 0 and y > 0) and ("(" .. x .. "," .. y .. ")") or "not set" end
    App.print("`wCenter: `2(" .. App.prefs.BTKCenterX .. "," .. App.prefs.BTKCenterY .. ")  `wPull: `2" .. spt(App.prefs.BTKSpot1X, App.prefs.BTKSpot1Y) .. " / " .. spt(App.prefs.BTKSpot2X, App.prefs.BTKSpot2Y))
    App.print("`wBet P1: `2" .. Arena.btkListText("BTKBet1List") .. "  `wBet P2: `2" .. Arena.btkListText("BTKBet2List"))
    App.print("`wBreak P1: `2" .. Arena.btkListText("BTKBreak1List") .. "  `wBreak P2: `2" .. Arena.btkListText("BTKBreak2List") .. "  `wTax: `2" .. Arena.btkListText("BTKTaxList"))
end
function Arena.host.setupAdvance()
    local st = App.state.btk.setup
    st.step = st.step + 1
    if st.step > #Arena.host.STEPS then Arena.host.setupFinish(); return end
    Arena.host.setupPrompt()
end
function Arena.host.setupNext()
    local st = App.state.btk.setup
    if not st.active then App.alert("`cNo setup running. Press Guided setup first."); return end
    local s = Arena.host.STEPS[st.step]
    local have
    if s.id == "center" then have = App.prefs.BTKCenterX > 0
    elseif s.id == "spot1" then have = App.prefs.BTKSpot1X > 0
    elseif s.id == "spot2" then have = App.prefs.BTKSpot2X > 0
    else have = #Arena.btkList(s.key) > 0 end
    if not have and not s.optional then App.alert("`cThis step needs at least one tile: " .. s.text); return end
    Arena.host.setupAdvance()
end
function Arena.host.setupCancel()
    local st = App.state.btk.setup
    if not st.active then App.alert("`cNo setup is running."); return end
    st.active = false
    Arena.host.restore(st.backup)
    Arena.host.saveWorld()
    App.alert("Setup cancelled, old layout restored")
end
function Arena.host.setupPunch(x, y)
    local st = App.state.btk.setup
    if not st.active then return end
    local s = Arena.host.STEPS[st.step]
    if s.id == "center" then
        local cx, cy = World.tilePosAny()
        if not cx then App.alert("`cYou are not in a world."); return end
        App.settings.set("BTKCenterX", cx); App.settings.set("BTKCenterY", cy)
        Arena.host.saveWorld()
        App.alert(string.format("Host center set to (%d, %d)", cx, cy))
        Arena.host.setupAdvance()
    elseif s.id == "spot1" or s.id == "spot2" then
        local idx = s.id == "spot1" and "1" or "2"
        App.settings.set("BTKSpot" .. idx .. "X", x); App.settings.set("BTKSpot" .. idx .. "Y", y)
        Arena.host.saveWorld()
        App.alert(string.format("Pull spot P%s set to (%d, %d)", idx, x, y))
        Arena.host.setupAdvance()
    else
        local max = Arena.host.stepMax(s)
        Arena.host.listAdd(s.key, max, s.label, x, y)
        if #Arena.btkList(s.key) >= max then Arena.host.setupAdvance() end
    end
end
function Arena.host.exportWorld()
    local key = App.state.btk.world
    if not key then App.alert("`cJoin a world first."); return end
    local function pts(l) local o = {}; for _, t in ipairs(l) do o[#o + 1] = "{" .. t.x .. ", " .. t.y .. "}" end return "{" .. table.concat(o, ", ") .. "}" end
    local line = string.format('["%s"] = { center = {%d, %d}, spot1 = {%d, %d}, spot2 = {%d, %d}, b1 = %s, b2 = %s, p1 = %s, p2 = %s, tax = %s },',
        key, App.prefs.BTKCenterX, App.prefs.BTKCenterY, App.prefs.BTKSpot1X, App.prefs.BTKSpot1Y, App.prefs.BTKSpot2X, App.prefs.BTKSpot2Y,
        pts(Arena.btkList("BTKBet1List")), pts(Arena.btkList("BTKBet2List")),
        pts(Arena.btkList("BTKBreak1List")), pts(Arena.btkList("BTKBreak2List")), pts(Arena.btkList("BTKTaxList")))
    pcall(Log, line)
    App.print("`wPaste this line into `bBK.PRESETS`w (also in the Logs tab):")
    App.print("`2" .. line)
end
Arena.host.VAL   = { [242] = 1, [1796] = 100, [7188] = 10000, [11550] = 1000000 }
Arena.host.LOCKS = { 11550, 7188, 1796, 242 }
Arena.host.NAMES = { [11550] = "Black GL", [7188] = "BGL", [1796] = "DL", [242] = "WL" }
Arena.host.UP    = { [7188] = { 11550 }, [1796] = { 7188, 11550 }, [242] = { 1796, 7188, 11550 } }
Arena.host.DOWN  = { [1796] = { 242 }, [7188] = { 1796, 242 }, [11550] = { 7188, 1796, 242 } }
Arena.host.STACK, Arena.host.MAXSTACKS = 250, 20
function Arena.host.fmt(wl)
    local parts = {}
    for _, id in ipairs(Arena.host.LOCKS) do
        local n = math.floor(wl / Arena.host.VAL[id]); wl = wl % Arena.host.VAL[id]
        if n > 0 then parts[#parts + 1] = n .. " " .. Arena.host.NAMES[id] end
    end
    return #parts == 0 and "0 WL" or table.concat(parts, " ")
end
function Arena.host.onTiles(tiles, fn)
    for _, o in ipairs(World.objectsList()) do
        if o and o.pos then
            local x, y = World.objTile(o)
            for _, t in ipairs(tiles) do if x == t.x and y == t.y then fn(o); break end end
        end
    end
end
function Arena.host.valueAt(tiles)
    local total = 0
    Arena.host.onTiles(tiles, function(o) if Arena.host.VAL[o.id] then total = total + (tonumber(o.amount) or 0) * Arena.host.VAL[o.id] end end)
    return total
end
function Arena.host.onGemArea(tiles, fn, id)
    for _, o in ipairs(World.objectsList()) do
        if o and o.id == (id or 112) and o.pos then
            local px, py = o.pos.x, o.pos.y
            for _, t in ipairs(tiles) do
                if px >= t.x * 32 - 32 and px < t.x * 32 + 64 and py >= t.y * 32 - 16 and py < t.y * 32 + 48 then fn(o); break end
            end
        end
    end
end
function Arena.host.gemsAt(tiles)
    local total = 0
    Arena.host.onGemArea(tiles, function(o) total = total + (tonumber(o.amount) or 0) end)
    return total
end
function Arena.host.pickupAt(tiles)
    Arena.host.onTiles(tiles, function(o)
        if Arena.host.VAL[o.id] then SendPacketRaw(false, { type = 11, value = o.oid, x = o.pos.x, y = o.pos.y }) end
    end)
end
function Arena.host.breakdown(wl)
    local out = {}
    for _, id in ipairs(Arena.host.LOCKS) do
        local n = math.floor(wl / Arena.host.VAL[id]); wl = wl % Arena.host.VAL[id]
        if n > 0 then out[#out + 1] = { id = id, n = n } end
    end
    return out
end
function Arena.host.tileHasSpace(t, wl)
    local stacks, free = 0, {}
    Arena.host.onTiles({ t }, function(o)
        stacks = stacks + 1
        free[o.id] = (free[o.id] or 0) + math.max(0, Arena.host.STACK - (tonumber(o.amount) or 0))
    end)
    for _, e in ipairs(Arena.host.breakdown(wl)) do
        stacks = stacks + math.ceil(math.max(0, e.n - (free[e.id] or 0)) / Arena.host.STACK)
        if stacks > Arena.host.MAXSTACKS then return false end
    end
    return stacks <= Arena.host.MAXSTACKS
end
function Arena.host.pickupGems(tiles)
    Arena.host.onGemArea(tiles, function(o)
        SendPacketRaw(false, { type = 11, value = o.oid, x = o.pos.x, y = o.pos.y })
    end)
end
function Arena.host.clearGemsSteps(steps, p)
    for _ = 1, 3 do
        steps[#steps + 1] = function()
            local gl, gr = Arena.host.gemsAt(p.p1), Arena.host.gemsAt(p.p2)
            local chands = {}
            local function add(o) chands[o.oid] = o end
            Arena.host.onGemArea(p.p1, add, Arena.CHAND_ID); Arena.host.onGemArea(p.p2, add, Arena.CHAND_ID)
            if gl + gr <= 0 and not next(chands) then return 0 end
            for _, o in pairs(chands) do SendPacketRaw(false, { type = 11, value = o.oid, x = o.pos.x, y = o.pos.y }) end
            Arena.host.worldLog(string.format("Gems collected off break tiles: left %d, right %d", gl, gr))
            Arena.host.pickupGems(p.p1); Arena.host.pickupGems(p.p2)
            return 70
        end
    end
end
function Arena.host.hostPhone()
    local phone, noPhone = Arena.host.phoneInfo()
    if phone then return phone, false end
    if Arena.btkPositions().center.x > 0 then return nil, false end
    return nil, noPhone
end
function Arena.host.compressStep(ctx)
    return function()
        for _, id in ipairs({ 242, 1796, 7188 }) do
            local have = App.owned(id)
            if have >= 100 and not ctx.skip[id] then
                local phone, noPhone = Arena.host.hostPhone()
                if not (id == 1796 and noPhone) then
                    Arena.host.compressSend(id, phone)
                    return { untilFn = function() return App.owned(id) < have end, timeout = 1500, poll = 20, after = 5,
                             finish = function() if App.owned(id) >= have then ctx.skip[id] = true end end }
                end
            end
        end
        return 0
    end
end
function Arena.host.fly(on)
    pcall(EditToggle, "Ghost Fly", on and true or (App.prefs.GhostFly and true or false))
end
function Arena.host.plainName(raw)
    local s = Util.displayName(raw)
    s = s:gsub("^@+%s*", ""):gsub("%s+[oO][fF]%s+[lL][eE][gG][eE][nN][dD]%s*$", "")
    return Util.clip(s)
end
function Arena.host.sideNames(refs1, refs2)
    local me = Social.self()
    local best = { { d = 49 }, { d = 49 } }
    local ok, list = pcall(Client.GetPlayers)
    if ok and type(list) == "table" then
        for _, pl in ipairs(list) do
            if type(pl) == "table" and pl.pos and not (me and pl.netid == me.netid) then
                local px, py = math.floor(pl.pos.x / 32), math.floor(pl.pos.y / 32)
                local d = { math.huge, math.huge }
                for s, refs in ipairs({ refs1, refs2 }) do
                    for _, t in ipairs(refs) do
                        local dd = (px - t.x) ^ 2 + (py - t.y) ^ 2
                        if dd < d[s] then d[s] = dd end
                    end
                end
                local s = d[1] <= d[2] and 1 or 2
                if d[s] < best[s].d then best[s] = { d = d[s], p = pl } end
            end
        end
    end
    local function nm(e)
        if not e.p then return "nil" end
        local n = Arena.host.plainName(e.p.name)
        return n ~= "" and n or "nil"
    end
    return nm(best[1]), nm(best[2]), best[1].p and best[1].p.netid, best[2].p and best[2].p.netid
end
function Arena.host.convertSend(src)
    if src == 11550 then Tracker.reply("dialog_name|info_box\nbuttonClicked|make_bluegl")
    else SendPacketRaw(false, { type = 10, value = src }) end
end
function Arena.host.compressSend(src, phone)
    if src == 242 then SendPacketRaw(false, { type = 10, value = 242 })
    elseif src == 1796 then
        local c = Arena.btkPositions().center
        local x, y = c.x, c.y
        if phone then x, y = phone.x, phone.y elseif x <= 0 then x, y = World.tilePos() end
        Tracker.reply("dialog_name|telephone\nnum|" .. App.prefs.BTKPhone .. "|\nx|" .. tostring(x) .. "|\ny|" .. tostring(y) .. "|\nbuttonClicked|bglconvert")
    else Tracker.reply("dialog_name|info_box\nbuttonClicked|make_bgl") end
end
function Arena.host.convStep(id, n, fast, phone, noPhone, st)
    return function()
        if App.owned(id) >= n or (st and st.failed) then return 0 end
        for _, src in ipairs(Arena.host.UP[id] or {}) do
            local have = App.owned(src)
            if have > 0 then
                Arena.host.convertSend(src)
                return { untilFn = function() return App.owned(src) < have end, timeout = 2500, after = 5, poll = 15,
                         finish = function() if st and App.owned(src) >= have then st.failed = true end end }
            end
        end
        for _, src in ipairs(Arena.host.DOWN[id] or {}) do
            local have = App.owned(src)
            if have >= 100 and not (noPhone and src == 1796) then
                Arena.host.compressSend(src, phone)
                return { untilFn = function() return App.owned(src) < have end, timeout = 2500, after = 5, poll = 15,
                         finish = function() if st and App.owned(src) >= have then st.failed = true end end }
            end
        end
        return 0
    end
end
function Arena.host.dropSteps(steps, id, n, fast)
    if n <= 0 then return end
    if not fast or App.owned(id) < n then
        for _ = 1, fast and 4 or 8 do steps[#steps + 1] = Arena.host.convStep(id, n, fast) end
    end
    local before
    steps[#steps + 1] = function()
        if App.owned(id) < n then App.alert("`cNot enough " .. Arena.host.NAMES[id] .. " to drop " .. n .. ", even after converting."); return "stop" end
        before = App.owned(id)
        Tracker.reply("dialog_name|drop\nitem_drop|" .. id .. "|\nitem_count|" .. n)
        return { untilFn = function() return App.owned(id) < before end, timeout = 2500, after = 0, poll = 12 }
    end
    steps[#steps + 1] = function()
        if App.owned(id) >= before then App.alert("`cThe " .. Arena.host.NAMES[id] .. " drop did not go through."); return "stop" end
        return 0
    end
end
function Arena.host.valueSteps(steps, wl) for _, e in ipairs(Arena.host.breakdown(wl)) do Arena.host.dropSteps(steps, e.id, e.n) end end
function Arena.host.fmtValue(wl)
    for _, id in ipairs(Arena.host.LOCKS) do
        local v = Arena.host.VAL[id]
        if wl >= v then
            if v == 1 then return wl .. " " .. Arena.host.NAMES[id] end
            if wl % (v // 100) == 0 then
                local s = string.format("%.2f", wl / v):gsub("0+$", ""):gsub("%.$", "")
                return s .. " " .. Arena.host.NAMES[id]
            end
            break
        end
    end
    local parts = {}
    for _, e in ipairs(Arena.host.breakdown(wl)) do parts[#parts + 1] = e.n .. " " .. Arena.host.NAMES[e.id] end
    return #parts > 0 and table.concat(parts, " ") or "0 WL"
end
Arena.host.LOWER = { [11550] = 7188, [7188] = 1796, [1796] = 242 }
function Arena.host.invValue()
    local v = 0
    local ok, inv = pcall(GetInventory)
    if ok and type(inv) == "table" then
        for _, it in ipairs(inv) do
            local val = Arena.host.VAL[it.id]
            if val then v = v + (it.amount or 0) * val end
        end
    end
    return v
end
function Arena.host.phoneInfo()
    local px, py = Bank.phone.find()
    local phone = px and { x = px, y = py } or nil
    return phone, (not phone) and (Arena.btkPositions().center.x <= 0)
end
function Arena.host.smartDropSteps(steps, id, n, tally, phone, noPhone)
    if n <= 0 then return end
    local function dropNow(take)
        local before = App.owned(id)
        Tracker.reply("dialog_name|drop\nitem_drop|" .. id .. "|\nitem_count|" .. take)
        return { untilFn = function() return App.owned(id) < before end, timeout = 2500, after = 0, poll = 12,
                 finish = function()
                     local gone = before - App.owned(id)
                     if gone <= 0 then App.alert("`cThe " .. Arena.host.NAMES[id] .. " drop did not go through."); tally.failed = true; return end
                     tally.dropped = tally.dropped + gone * Arena.host.VAL[id]
                     if gone < take then tally.failed = true end
                 end }
    end
    steps[#steps + 1] = function()
        if tally.failed then return "stop" end
        if App.owned(id) >= n then return dropNow(n) end
        local conv, st = {}, {}
        for _ = 1, 4 do conv[#conv + 1] = Arena.host.convStep(id, n, true, phone, noPhone, st) end
        conv[#conv + 1] = function()
            if tally.failed then return "stop" end
            local take, extra = math.min(App.owned(id), n), {}
            if n - take > 0 then
                if Arena.host.LOWER[id] then Arena.host.smartDropSteps(extra, Arena.host.LOWER[id], (n - take) * 100, tally, phone, noPhone)
                else tally.failed = true end
            end
            if take > 0 then table.insert(extra, 1, function() if tally.failed then return "stop" end return dropNow(take) end) end
            return { insert = extra, after = 0 }
        end
        return { insert = conv, after = 0 }
    end
end
function Arena.host.isPlain(n) return n == 100 or n == 200 end
function Arena.host.plan(id, n, total) if Arena.host.isPlain(n) then return { { id = id, n = n } } end return Arena.host.breakdown(total) end
function Arena.host.fmtAsked(id, n, total) return Arena.host.isPlain(n) and (n .. " " .. Arena.host.NAMES[id]) or Arena.host.fmtValue(total) end
function Arena.host.dropCmd(id, n)
    if not Arena.host.VAL[id] then App.alert("`4Unknown lock ID: " .. tostring(id)); return end
    if App.state.cmdBusy then
        if App.state.cmdBusyAt and Script.GetTime() - App.state.cmdBusyAt > 20000 then
            App.state.cmdBusy, App.state.cmdBusyAt = false, nil
        else
            App.alert("`cA drop is already running.")
            return
        end
    end
    local total = n * Arena.host.VAL[id]
    local have = Arena.host.invValue()
    if have < total then App.alert("`cNot enough locks: you need " .. Arena.host.fmtAsked(id, n, total) .. " but have " .. Arena.host.fmtValue(have) .. "."); return end
    local tally, steps = { dropped = 0, failed = false }, {}
    local phone, noPhone = Arena.host.phoneInfo()
    for _, e in ipairs(Arena.host.plan(id, n, total)) do Arena.host.smartDropSteps(steps, e.id, e.n, tally, phone, noPhone) end
    App.state.cmdBusy, App.state.cmdBusyAt = true, Script.GetTime()
    local ok, err = pcall(World.runSeq, steps, function()
        App.state.cmdBusy, App.state.cmdBusyAt = false, nil
        if tally.dropped > 0 then Tracker.record("Dropped", "WL value (proxy drops)", tally.dropped); App.alert("Dropped " .. ((Arena.host.isPlain(n) and tally.dropped == total) and (n .. " " .. Arena.host.NAMES[id]) or Arena.host.fmtValue(tally.dropped))) end
        if tally.failed or tally.dropped < total then App.alert("`cOnly dropped " .. Arena.host.fmtValue(tally.dropped) .. " of " .. Arena.host.fmtAsked(id, n, total) .. ".") end
    end)
    if not ok then
        App.state.cmdBusy, App.state.cmdBusyAt = false, nil
        Tracker.write("Errors", "dropCmd failed: " .. tostring(err))
        App.alert("`4Drop failed: check the Logs tab.")
    end
end
function Arena.host.run(name, steps, finally)
    local b = App.state.btk
    if b.busy then App.alert("`c" .. name .. ": another round action is still running."); return end
    b.busy = true
    local epoch = Arena.host.epoch or 0
    local function go()
        World.runSeq(steps, function(stopped)
            if finally and (Arena.host.epoch or 0) == epoch then pcall(finally, stopped) end
            b.quietUntil = Script.GetTime() + 800
            b.busy = false
        end)
    end
    local function wait()
        if b.ch.busy or App.state.cvBusy or Bank.phone.autoRunning() then App.later(100, wait) else go() end
    end
    wait()
end
function Arena.host.centerStep() return function() local c = Arena.btkPositions().center; if c.x > 0 then return World.goTo(c.x, c.y) end return 0 end end
function Arena.host.take()
    local b, p = App.state.btk, Arena.btkPositions()
    if (b.prize or 0) > 0 then App.alert("`cA round is already running. Drop the prize first (or /btkreset)."); return end
    if #p.b1 == 0 or #p.b2 == 0 then App.alert("`cSet the bet tiles for both players first."); return end
    b.m = nil
    local ctx = { skip = {} }
    local function refs(bets, breaks)
        local r = {}
        for _, t in ipairs(bets) do r[#r + 1] = t end
        for _, t in ipairs(breaks) do r[#r + 1] = t end
        return r
    end
    local function readBets()
        ctx.v1, ctx.v2 = Arena.host.valueAt(p.b1), Arena.host.valueAt(p.b2)
        if ctx.v1 <= 0 or ctx.v2 <= 0 then App.alert("`cWaiting for both bets. P1 " .. Arena.host.fmt(ctx.v1) .. ", P2 " .. Arena.host.fmt(ctx.v2)); return false end
        if ctx.v1 ~= ctx.v2 then App.alert("`cBets are not equal. P1 " .. Arena.host.fmt(ctx.v1) .. " vs P2 " .. Arena.host.fmt(ctx.v2)); return false end
        return true
    end
    local steps = {
        function()
            if not readBets() then return "stop" end
            b.n1, b.n2, b.id1, b.id2 = Arena.host.sideNames(refs(p.b1, p.p1), refs(p.b2, p.p2))
            local s1, s2 = b.seats and b.seats[1], b.seats and b.seats[2]
            if b.auto.on and s1 then b.n1, b.id1 = s1.name, s1.netid end
            if b.auto.on and s2 then b.n2, b.id2 = s2.name, s2.netid end
            if not b.n1 or b.n1 == "nil" then b.n1 = "P1" end
            if not b.n2 or b.n2 == "nil" then b.n2 = "P2" end
            return 0
        end,
        Arena.host.centerStep(),
        function()
            if not readBets() then return "stop" end
            ctx.before = Arena.host.invValue()
            return 0
        end,
    }
    local pickLoop
    pickLoop = function(n)
        return function()
            if Arena.host.valueAt(p.b1) + Arena.host.valueAt(p.b2) == 0 or n > 12 then return 0 end
            Arena.host.pickupAt(p.b1); Arena.host.pickupAt(p.b2)
            return { insert = { Arena.host.compressStep(ctx), pickLoop(n + 1) }, after = 80 }
        end
    end
    steps[#steps + 1] = pickLoop(1)
    steps[#steps + 1] = function() return 60 end
    steps[#steps + 1] = function()
        local left = Arena.host.valueAt(p.b1) + Arena.host.valueAt(p.b2)
        if left > 0 then App.alert("`cCould not pick up everything (" .. Arena.host.fmt(left) .. " left). Move closer and take again."); return "stop" end
        local total = ctx.v1 + ctx.v2
        local got = Arena.host.invValue() - ctx.before
        if got < total then App.alert("`cOnly " .. Arena.host.fmt(got) .. " of " .. Arena.host.fmt(total) .. " reached your backpack. Check it before dropping.") end
        local tax = math.ceil(total * App.prefs.BTKTaxPct / 100)
        b.p1, b.p2, b.total, b.tax, b.prize, b.winner = ctx.v1, ctx.v2, total, tax, total - tax, nil
        Ui.chat.sendRaw("`wBET: `2" .. Arena.host.fmt(ctx.v1) .. " `5each  " .. Ui.chat.name(b.n1) .. "`w VS " .. Ui.chat.name(b.n2) .. "`w")
        App.alert("Prize " .. Arena.host.fmt(b.prize) .. " (" .. App.prefs.BTKTaxPct .. "% tax " .. Arena.host.fmt(tax) .. ")")
        Arena.host.worldLog(string.format("Bets collected: %s %s, %s %s | pot %s, tax %s, prize %s", tostring(b.n1), Arena.host.fmt(ctx.v1), tostring(b.n2), Arena.host.fmt(ctx.v2), Arena.host.fmt(total), Arena.host.fmt(tax), Arena.host.fmt(b.prize)))
        return 0
    end
    Arena.host.clearGemsSteps(steps, p)
    steps[#steps + 1] = function()
        if App.prefs.BTKMode == 1 and (#Arena.breakTiles(1) + #Arena.breakTiles(2)) > 0 and not App.state.btk.ch.active and not App.state.btk.auto.on then
            Arena.chandStart()
        end
        return 0
    end
    Arena.host.run("Take bets", steps)
end
function Arena.host.outerTile(list, side)
    local best
    for _, t in ipairs(list) do
        if not best or (side < 0 and t.x < best.x) or (side > 0 and t.x > best.x) then best = t end
    end
    return best
end
function Arena.host.faceDrop(tile, z)
    SendPacketRaw(false, { type = 0, x = (tile.x + z) * 32, y = tile.y * 32, px = -1, py = -1, state = (z == 1 and 48 or 32) })
end
function Arena.host.resetRound()
    local b = App.state.btk
    if b.busy then App.alert("`cWait for the running action to finish first."); return end
    if b.ch.active then Arena.chandStop() end
    b.p1, b.p2, b.total, b.tax, b.prize, b.winner, b.n1, b.n2 = 0, 0, 0, 0, 0, nil, nil, nil
    b.m = nil
    App.alert("Round reset")
end
function Arena.host.drop()
    local b, p = App.state.btk, Arena.btkPositions()
    if not b.winner then App.alert("`cCheck the gems first."); return end
    if (b.prize or 0) <= 0 then App.alert("`cTake the bets first."); return end
    if #p.b1 == 0 or #p.b2 == 0 then App.alert("`cSet the bet tiles first."); return end
    local phone, noPhone = Arena.host.hostPhone()
    local winner, prize, tax, p1v, p2v = b.winner, b.prize, b.tax, b.p1, b.p2
    local snap = { p1 = p1v, p2 = p2v, n1 = b.n1, n2 = b.n2, winner = winner }
    local function reset() b.p1, b.p2, b.total, b.tax, b.prize, b.winner, b.n1, b.n2, b.m = 0, 0, 0, 0, 0, nil, nil, nil, nil end
    local steps = { function() Arena.host.fly(true); return 30 end, Arena.host.centerStep() }
    if winner == "Draw" then
        local t1, t2 = { dropped = 0, failed = false }, { dropped = 0, failed = false }
        local l1, l2 = Arena.host.outerTile(p.b1, -1), Arena.host.outerTile(p.b2, 1)
        steps[#steps + 1] = function() App.alert("Draw. Returning the bets"); Arena.host.faceDrop(l1, -1); return 50 end
        for _, e in ipairs(Arena.host.breakdown(p1v)) do Arena.host.smartDropSteps(steps, e.id, e.n, t1, phone, noPhone) end
        steps[#steps + 1] = function() Arena.host.faceDrop(l2, 1); return 50 end
        for _, e in ipairs(Arena.host.breakdown(p2v)) do Arena.host.smartDropSteps(steps, e.id, e.n, t2, phone, noPhone) end
        Arena.host.clearGemsSteps(steps, p)
        steps[#steps + 1] = Arena.host.centerStep()
        Arena.host.run("Drop", steps, function()
            Arena.host.fly(false)
            local r1, r2 = math.max(0, p1v - t1.dropped), math.max(0, p2v - t2.dropped)
            Arena.host.worldLog(string.format("Bets returned (draw): P1 %s, P2 %s", Arena.host.fmt(t1.dropped), Arena.host.fmt(t2.dropped)))
            if r1 + r2 <= 0 then reset(); App.alert("Round reset")
            else
                b.p1, b.p2 = r1, r2
                App.alert("`cNot every bet went back (P1 owed " .. Arena.host.fmt(r1) .. ", P2 owed " .. Arena.host.fmt(r2) .. "). Press drop again.")
            end
        end)
        return
    end
    local side = winner == "Left" and -1 or 1
    local lt = Arena.host.outerTile(winner == "Left" and p.b1 or p.b2, side)
    local tally, paid = { dropped = 0, failed = false }, false
    steps[#steps + 1] = function() Arena.host.faceDrop(lt, side); return 50 end
    for _, e in ipairs(Arena.host.breakdown(prize)) do Arena.host.smartDropSteps(steps, e.id, e.n, tally, phone, noPhone) end
    steps[#steps + 1] = function()
        if tally.dropped < prize then return "stop" end
        paid = true
        local wname = winner == "Left" and snap.n1 or snap.n2
        if not wname or wname == "nil" or wname == "" then wname = winner end
        App.alert(wname .. " wins. Dropped " .. Arena.host.fmt(prize))
        Arena.host.worldLog(string.format("Prize dropped: %s to %s (%s)", Arena.host.fmt(prize), winner, tostring(winner == "Left" and snap.n1 or snap.n2)))
        reset()
        return 0
    end
    Arena.host.clearGemsSteps(steps, p)
    steps[#steps + 1] = Arena.host.centerStep()
    local taxT = { dropped = 0, failed = false }
    local taxTarget = math.floor(tax * App.prefs.BTKTaxShare / 100)
    local tiles = {}
    for _, t in ipairs(p.tax) do tiles[#tiles + 1] = t end
    table.sort(tiles, function(a, c) return a.x < c.x end)
    for _ = 1, 2 do
        for _, t in ipairs(tiles) do
            steps[#steps + 1] = function()
                local rem = taxTarget - taxT.dropped
                if rem <= 0 or not Arena.host.tileHasSpace(t, rem) then return 0 end
                return { insert = {
                    function()
                        local px, py = World.tilePos()
                        if px == t.x + 1 and py == t.y then return 0 end
                        pcall(FlyPath, t.x + 1, t.y, 240)
                        return { untilFn = function() local qx, qy = World.tilePos(); return qx == t.x + 1 and qy == t.y end,
                                 timeout = 8000, after = 500 }
                    end,
                    function()
                        local px, py = World.tilePos()
                        if px ~= t.x + 1 or py ~= t.y then App.alert("`cCould not reach the tax tile at (" .. t.x .. "," .. t.y .. ")."); return 0 end
                        World.snapTo(t.x + 1, t.y, 48)
                        local drops = {}
                        for _, e in ipairs(Arena.host.breakdown(taxTarget - taxT.dropped)) do
                            Arena.host.smartDropSteps(drops, e.id, e.n, taxT, phone, noPhone)
                        end
                        return { insert = drops, after = 40 }
                    end,
                }, after = 0 }
            end
        end
    end
    steps[#steps + 1] = Arena.host.centerStep()
    Arena.host.run("Drop", steps, function()
        Arena.host.fly(false)
        if not paid then
            local rest = prize - tally.dropped
            if rest > 0 then
                b.prize = rest
                App.alert("`cOnly " .. Arena.host.fmt(tally.dropped) .. " of " .. Arena.host.fmt(prize) .. " went out. Press drop again for the rest.")
                return
            end
            paid = true; reset()
        end
        if taxT.dropped > 0 then App.alert("Tax dropped: " .. Arena.host.fmt(taxT.dropped)) end
        Arena.host.worldLog(string.format("Tax dropped: %s of %s", Arena.host.fmt(taxT.dropped), Arena.host.fmt(tax)))
        if tax > 0 and taxTarget > 0 and #tiles == 0 then App.alert("`cNo tax tiles set, kept tax.") end
        if taxTarget - taxT.dropped > 0 and #tiles > 0 then App.alert("`cTax tiles had no room for " .. Arena.host.fmt(taxTarget - taxT.dropped) .. ", kept it.") end
        Tracker.write("General", string.format("%s round: %s won %s (tax %s)", App.prefs.BTKMode == 2 and "BJ" or "BTK", winner, Arena.host.fmt(prize), Arena.host.fmt(tax)))
        App.alert("Round reset")
    end)
end
App.state.btk.auto = { on = false, phase = "Idle", nextAt = 0, stable = 0, unequal = 0 }
function Arena.seatName(i)
    local seat = App.state.btk.seats[i]
    return seat and seat.name or ("P" .. i)
end
function Arena.playerHere(netid)
    local ok, list = pcall(Client.GetPlayers)
    if not ok or type(list) ~= "table" then return true end
    for _, pl in ipairs(list) do if pl.netid == netid then return true end end
    return false
end
function Arena.pullTo(i, seat)
    local x, y = App.prefs["BTKSpot" .. i .. "X"], App.prefs["BTKSpot" .. i .. "Y"]
    Arena.host.run("Pull", {
        function() return World.goTo(x, y) end,
        function()
            Tracker.reply("dialog_name|popup\nnetID|" .. seat.netid .. "|\nbuttonClicked|pull")
            return 900
        end,
        Arena.host.centerStep(),
        function()
            App.alert(seat.name .. " is P" .. i .. ". Drop your bet")
            return 0
        end,
    })
end
Arena.host.STOP_WORDS = { stop = true, stand = true, stay = true, hold = true, pass = true, st = true, s = true, berhenti = true, cukup = true }
Arena.host.GO_WORDS = { go = true, hit = true, more = true, ["break"] = true, g = true, h = true, lanjut = true, tambah = true }
Arena.host.SINGLE = { st = true, s = true, g = true, h = true }
function Arena.host.cleanChat(message)
    local t = Social.plain(message):lower()
    t = t:gsub("%b()", " "):gsub("%b[]", " "):gsub("<[^>]*>", " ")
    t = t:gsub("^[%s:%-]+", ""):gsub("%s+", " ")
    return Util.clip(t)
end
function Arena.host.hasWord(text, word)
    word = tostring(word or ""):lower()
    if word == "" or text == "" then return false end
    local firstAlnum, lastAlnum = word:sub(1, 1):match("%w") ~= nil, word:sub(-1):match("%w") ~= nil
    local init = 1
    while true do
        local s, e = text:find(word, init, true)
        if not s then return false end
        local okBefore = s == 1 or not firstAlnum or not text:sub(s - 1, s - 1):match("[%w]")
        local okAfter = e == #text or not lastAlnum or not text:sub(e + 1, e + 1):match("[%w]")
        if okBefore and okAfter then return true end
        init = s + 1
    end
end
function Arena.host.parseBjChoice(message)
    local tokens = {}
    for w in Arena.host.cleanChat(message):gmatch("[%a']+") do tokens[#tokens + 1] = w end
    for _, w in ipairs(tokens) do
        if #tokens <= 2 or not Arena.host.SINGLE[w] then
            if Arena.host.STOP_WORDS[w] then return "stop" end
            if Arena.host.GO_WORDS[w] then return "go" end
        end
    end
    return nil
end
function Arena.host.seatForSpeaker(netid, asking)
    local b = App.state.btk
    local seat = b.seats[asking]
    if seat and seat.netid then return seat.netid == netid end
    local ok, pl = pcall(GetPlayer, netid)
    if not ok or type(pl) ~= "table" or not pl.pos then return false end
    local p = Arena.btkPositions()
    local px, py = math.floor(pl.pos.x / 32), math.floor(pl.pos.y / 32)
    local function minDist(bets, breaks)
        local d = math.huge
        for _, list in ipairs({ bets, breaks }) do
            for _, t in ipairs(list) do
                local dd = (px - t.x) ^ 2 + (py - t.y) ^ 2
                if dd < d then d = dd end
            end
        end
        return d
    end
    local d1, d2 = minDist(p.b1, p.p1), minDist(p.b2, p.p2)
    local side = (d1 <= d2) and 1 or 2
    if side == asking and math.min(d1, d2) <= 100 then
        b.seats[asking] = { netid = netid, name = Arena.host.plainName(pl.name) }
        return true
    end
    return false
end
function Arena.isSeated(netid)
    local b = App.state.btk
    return (b.seats[1] and b.seats[1].netid == netid) or (b.seats[2] and b.seats[2].netid == netid) or false
end
function Arena.host.processJoins()
    local a, b = App.state.btk.auto, App.state.btk
    if not a.joinQ or #a.joinQ == 0 then return end
    if not a.on or not a.pull or a.phase ~= "bets" then a.joinQ = {}; return end
    if b.busy or App.state.cvBusy or Bank.phone.autoRunning() then return end
    while #a.joinQ > 0 do
        local netid = table.remove(a.joinQ, 1)
        local i = (not b.seats[1] and 1) or (not b.seats[2] and 2)
        if not i then a.joinQ = {}; return end
        if Arena.playerHere(netid) and not Arena.isSeated(netid) then
            local ok, pl = pcall(GetPlayer, netid)
            local name = ok and type(pl) == "table" and Arena.host.plainName(pl.name) or ("P" .. i)
            if name == "" then name = "P" .. i end
            b.seats[i] = { netid = netid, name = name, at = Script.GetTime() }
            Arena.host.logEvent("Seated P" .. i .. ": " .. name .. " (netid " .. netid .. ")")
            Arena.pullTo(i, b.seats[i])
            if not (b.seats[1] and b.seats[2]) then
                App.alert(name .. " joined. Please wait for another player, type " .. App.prefs.BTKJoinWord .. " to join")
            end
            return
        end
    end
end
function Arena.host.onChat(netid, message)
    local a, b = App.state.btk.auto, App.state.btk
    netid = tonumber(netid)
    local me = Social.self()
    if not netid or (me and netid == me.netid) then return end
    local text = Arena.host.cleanChat(message)
    if text == "" then return end
    if not a.on then
        if App.prefs.BTKMode == 2 and b.m and b.m.ask and not b.busy and (b.prize or 0) > 0 and not b.winner then
            local choice = Arena.host.parseBjChoice(message)
            if choice and Arena.host.seatForSpeaker(netid, b.m.ask) then
                if choice == "go" then Arena.host.bjGo() else Arena.host.bjStop() end
            end
        end
        return
    end
    if a.pull and a.phase == "bets" and Arena.host.hasWord(text, App.prefs.BTKJoinWord) then
        if Arena.isSeated(netid) then return end
        a.joinQ = a.joinQ or {}
        for _, q in ipairs(a.joinQ) do if q == netid then return end end
        if #a.joinQ >= 6 then return end
        a.joinQ[#a.joinQ + 1] = netid
        Arena.host.processJoins()
        return
    end
    if text == "back" and a.phase == "bets" and not b.busy then
        for i = 1, 2 do
            if b.seats[i] and b.seats[i].netid == netid then Arena.host.refund(i); return end
        end
        return
    end
    if a.phase == "bj" and not a.asking then
        local choice = Arena.host.parseBjChoice(message)
        if choice then
            for i = 1, 2 do
                if b.seats[i] and b.seats[i].netid == netid then
                    local t = Arena.breakTiles(i)[1]
                    if t and Arena.chandBroken(t) then a.early = a.early or {}; a.early[i] = choice end
                end
            end
        end
        return
    end
    if a.phase == "bj" and a.asking then
        local choice = Arena.host.parseBjChoice(message)
        if choice and Arena.host.seatForSpeaker(netid, a.asking) then
            a.answer = choice
            a.nextAt = 0
        end
    end
end
function Arena.host.refund(i)
    local b, p = App.state.btk, Arena.btkPositions()
    local mine, theirs = i == 1 and p.b1 or p.b2, i == 1 and p.b2 or p.b1
    local ctx, tally, owed = { skip = {} }, { dropped = 0, failed = false }, 0
    local function pick(n)
        return function()
            if Arena.host.valueAt(mine) == 0 or n > 12 then return 0 end
            Arena.host.pickupAt(mine)
            return { insert = { Arena.host.compressStep(ctx), pick(n + 1) }, after = 450 }
        end
    end
    Arena.host.run("Refund", {
        function() Arena.host.fly(true); return 150 end,
        Arena.host.centerStep(),
        function()
            owed = Arena.host.valueAt(mine)
            if owed <= 0 or Arena.host.valueAt(theirs) > 0 then return "stop" end
            ctx.before = Arena.host.invValue()
            return 0
        end,
        pick(1),
        function() return 400 end,
        function()
            local got = Arena.host.invValue() - ctx.before
            if Arena.host.valueAt(mine) > 0 or got < owed then
                Arena.host.autoStop("`cRefund could not pick up the whole bet (" .. Arena.host.fmt(owed) .. "). Auto host paused, return it by hand.")
                return "stop"
            end
            local side = i == 1 and -1 or 1
            Arena.host.faceDrop(Arena.host.outerTile(mine, side), side)
            local phone, noPhone = Arena.host.hostPhone()
            local drops = {}
            for _, e in ipairs(Arena.host.breakdown(owed)) do Arena.host.smartDropSteps(drops, e.id, e.n, tally, phone, noPhone) end
            drops[#drops + 1] = function()
                if tally.dropped < owed then return "stop" end
                App.alert("Returned " .. Arena.host.fmt(owed) .. " to " .. Arena.seatName(i))
                b.seats[i] = nil
                return 0
            end
            return { insert = drops, after = 800 }
        end,
        Arena.host.centerStep(),
    }, function()
        Arena.host.fly(false)
        if owed > 0 and tally.dropped > 0 and tally.dropped < owed then
            Arena.host.autoStop("`cOnly " .. Arena.host.fmt(tally.dropped) .. " of " .. Arena.host.fmt(owed) .. " was returned. Pay the rest by hand.")
        elseif tally.failed and tally.dropped == 0 then
            Arena.host.autoStop("`cThe refund drop failed. Return " .. Arena.host.fmt(owed) .. " by hand.")
        end
    end)
end
function Arena.host.autoStart(pull)
    local a, b, p = App.state.btk.auto, App.state.btk, Arena.btkPositions()
    if not Arena.host.currentWorld() then App.alert("`cJoin a world first."); return end
    if a.on then App.alert("`cAuto host is already running."); return end
    if (b.prize or 0) > 0 then App.alert("`cA round is still open. Finish it with Drop prize or Reset round."); return end
    if p.center.x <= 0 then App.alert("`cSet the host center tile first."); return end
    if #p.b1 == 0 or #p.b2 == 0 then App.alert("`cSet the bet tiles for both players first."); return end
    if #p.p1 == 0 or #p.p2 == 0 then App.alert("`cSet break tiles for both players first."); return end
    if pull and (App.prefs.BTKSpot1X <= 0 or App.prefs.BTKSpot2X <= 0) then App.alert("`cSet the P1/P2 pull spots first (/btkspot1, /btkspot2)."); return end
    a.on, a.phase, a.nextAt, a.stable, a.unequal = true, "start", 0, 0, 0
    a.pull = pull and true or false
    a.hit21At = {}
    a.joinQ = {}
    b.seats, b.winner = {}, nil
    Arena.host.logEvent(a.pull and "Full Auto Host started (pulls players)" or "Auto Host started (no pulling)")
    App.alert(a.pull and "Full Auto Host started" or "Auto Host started: get players onto the bet tiles yourself")
end
function Arena.host.autoStop(msg)
    local a = App.state.btk.auto
    if not a.on then return end
    a.on, a.phase, a.waiting, a.btk1, a.asking = false, "Idle", false, nil, nil
    Arena.host.logEvent("Auto host stopped: " .. (msg or "manual stop"))
    App.alert(msg or "Auto host stopped")
end
function Arena.host.autoLabel(i)
    local a = App.state.btk.auto
    if a.extra then return Arena.seatName(i) .. " (TIE BREAKER)" end
    if App.prefs.BTKMode ~= 2 then return Arena.seatName(i) end
    local r = a.breaks[i] + 1
    return "P" .. i .. " R" .. r .. (r == 3 and " (LAST ROUND)" or "")
end
function Arena.host.later(who)
    local a = App.state.btk.auto
    a.pending, a.ready, a.nextAt = who, false, Script.GetTime() + 400
end
function Arena.startBreak(who)
    local a = App.state.btk.auto
    a.targets, a.who, a.btk1, a.hit21At = {}, who, nil, {}
    a.early = {}
    if App.prefs.BTKMode == 1 and App.prefs.BTKChandTiles == 1 and not a.extra then
        local list = {}
        for _, i in ipairs(who) do
            local t = Arena.breakTiles(i)[1]
            if not t then Arena.host.autoStop("`cMissing break tile for P" .. i .. "."); return end
            list[#list + 1] = { side = i, x = t.x, y = t.y, n = 0, placed = false, at = 0, seen = false, fails = 0 }
        end
        a.btk1 = { tiles = list, max = 3, startedAt = Script.GetTime(), brokeAt = nil, lastGems = -1, gemsStable = 0, announced = false }
        a.ready = false
        local steps = { Arena.host.centerStep() }
        for _, entry in ipairs(list) do
            steps[#steps + 1] = function()
                if not Arena.chandTileEmpty(entry) then
                    entry.n, entry.placed, entry.at, entry.seen = 1, true, Script.GetTime(), true
                    return 100
                end
                if App.owned(Arena.CHAND_ID) <= 0 then Arena.host.autoStop("`cNo chandeliers left in your inventory. Auto host paused."); return "stop" end
                SendPacketRaw(false, { type = 3, value = Arena.CHAND_ID, px = entry.x, py = entry.y, x = entry.x * 32, y = entry.y * 32 })
                entry.n, entry.placed, entry.at, entry.seen = 1, true, Script.GetTime(), false
                Arena.host.worldLog(string.format("Chandelier placed at (%d,%d) 1/3 for %s", entry.x, entry.y, Arena.seatName(entry.side)))
                return 100
            end
        end
        steps[#steps + 1] = Arena.host.confirmChands(list, 1800)
        steps[#steps + 1] = function()
            for _, entry in ipairs(list) do
                if Arena.chandTileEmpty(entry) then Arena.host.autoStop("`cA chandelier was not seen on its tile. Auto host paused."); return "stop" end
                entry.seen = true
            end
            App.alert(Arena.seatName(1) .. " and " .. Arena.seatName(2) .. ": break now (3 chandeliers each)")
            a.btk1.startedAt = Script.GetTime()
            a.ready = true
            return 0
        end
        Arena.host.run("Chandeliers", steps)
        return
    end
    local steps = { Arena.host.centerStep() }
    for _, i in ipairs(who) do
        local tiles = a.extra and (Arena.breakTiles(i)[1] and { Arena.breakTiles(i)[1] } or {}) or Arena.breakTiles(i)
        for _, t in ipairs(tiles) do
            a.targets[#a.targets + 1] = { x = t.x, y = t.y, side = i }
            steps[#steps + 1] = function()
                if not Arena.chandTileEmpty(t) then return 100 end
                if App.owned(Arena.CHAND_ID) <= 0 then Arena.host.autoStop("`cNo chandeliers left in your inventory. Auto host paused."); return "stop" end
                SendPacketRaw(false, { type = 3, value = Arena.CHAND_ID, px = t.x, py = t.y, x = t.x * 32, y = t.y * 32 })
                Arena.host.worldLog(string.format("Chandelier placed at (%d,%d) for %s", t.x, t.y, Arena.seatName(i)))
                return 100
            end
        end
    end
    steps[#steps + 1] = Arena.host.confirmChands(a.targets, 1800)
    steps[#steps + 1] = function()
        for _, t in ipairs(a.targets) do
            if Arena.chandTileEmpty(t) then Arena.host.autoStop("`cA chandelier was not seen on its tile. Auto host paused, check it."); return "stop" end
        end
        local names = {}
        for _, i in ipairs(who) do names[#names + 1] = Arena.host.autoLabel(i) end
        App.alert(table.concat(names, " and ") .. ": break now")
        a.placedAt, a.gemsStable, a.lastGems, a.ready, a.brokeAt = Script.GetTime(), 0, -1, true, nil
        return 0
    end
    a.ready = false
    Arena.host.run("Chandeliers", steps)
end
function Arena.btk1Step(now)
    local a = App.state.btk.auto
    local st = a.btk1
    if not st or not a.ready then return false end
    if now - st.startedAt > App.prefs.BTKAutoTimeout * 1000 then
        Arena.host.autoStop("`cBreak timed out. Auto host paused, finish the round by hand.")
        return false
    end
    local toPlace, allDone = nil, true
    for _, t in ipairs(st.tiles) do
        if t.placed then
            if not Arena.chandTileEmpty(t) then
                t.seen, t.fails = true, 0
            elseif now - t.at > 1800 then
                t.placed = false
                if t.seen then
                    Arena.host.worldLog(string.format("Chandelier broken at (%d,%d) %d/%d", t.x, t.y, t.n, st.max))
                else
                    t.n = math.max(0, t.n - 1)
                    t.fails = (t.fails or 0) + 1
                    if t.fails >= 3 then
                        Arena.host.autoStop(string.format("`cCould not place chandelier at (%d,%d). Auto host paused.", t.x, t.y))
                        return false
                    end
                end
            end
        end
        if not t.placed and t.n < st.max and not toPlace then toPlace = t end
        if t.placed or t.n < st.max then allDone = false end
    end
    if toPlace and not App.state.btk.busy and Arena.chandTileEmpty(toPlace) then
        if App.owned(Arena.CHAND_ID) <= 0 then
            Arena.host.autoStop("`cNo chandeliers left in your inventory. Auto host paused.")
            return false
        end
        local t = toPlace
        Arena.host.run("Chandeliers", {
            Arena.host.centerStep(),
            function()
                SendPacketRaw(false, { type = 3, value = Arena.CHAND_ID, px = t.x, py = t.y, x = t.x * 32, y = t.y * 32 })
                t.n, t.placed, t.at, t.seen = t.n + 1, true, Script.GetTime(), false
                Arena.host.worldLog(string.format("Chandelier placed at (%d,%d) %d/%d for %s", t.x, t.y, t.n, st.max, Arena.seatName(t.side)))
                return 90
            end,
        })
        return false
    end
    if not allDone then st.brokeAt = nil; return false end
    st.brokeAt = st.brokeAt or now
    local gems = Arena.host.gemsAt(Arena.breakTiles(1)) + Arena.host.gemsAt(Arena.breakTiles(2))
    if gems == st.lastGems then st.gemsStable = st.gemsStable + 1 else st.gemsStable, st.lastGems = 0, gems end
    if st.gemsStable < 3 then return false end
    if gems <= 0 and now - st.brokeAt < 2000 then return false end
    return true
end
function Arena.host.checkInstant21(now, who)
    if App.prefs.BTKMode ~= 2 then return nil end
    local a = App.state.btk.auto
    a.hit21At = a.hit21At or {}
    local ready21 = {}
    for _, i in ipairs(who) do
        local tiles = Arena.breakTiles(i)
        local broken = (#tiles > 0)
        for _, t in ipairs(tiles) do if not Arena.chandBroken(t) then broken = false; break end end
        local g = broken and Arena.host.gemsAt(tiles) or 0
        if broken and g == 21 then
            a.hit21At[i] = a.hit21At[i] or now
            if now - a.hit21At[i] >= 350 then ready21[#ready21 + 1] = i end
        else
            a.hit21At[i] = nil
        end
    end
    if #ready21 == 1 then
        local other = 3 - ready21[1]
        if Arena.host.gemsAt(Arena.breakTiles(other)) == 21 then return nil end
        return ready21[1]
    end
    return nil
end
function Arena.breakDone(now)
    local a = App.state.btk.auto
    if a.btk1 then return Arena.btk1Step(now) end
    if not a.ready then return false end
    local allGone = true
    for _, t in ipairs(a.targets) do if not Arena.chandBroken(t) then allGone = false end end
    if allGone then a.brokeAt = a.brokeAt or now else a.brokeAt = nil end
    for _, t in ipairs(a.targets) do
        if not Arena.chandBroken(t) then
            if now - a.placedAt > App.prefs.BTKAutoTimeout * 1000 then Arena.host.autoStop("`cBreak timed out. Auto host paused, finish the round by hand.") end
            return false
        end
    end
    local gems = Arena.host.gemsAt(Arena.breakTiles(1)) + Arena.host.gemsAt(Arena.breakTiles(2))
    if gems == a.lastGems then a.gemsStable = a.gemsStable + 1 else a.gemsStable, a.lastGems = 0, gems end
    if a.gemsStable < 3 then return false end
    for _, i in ipairs(a.who) do
        if Arena.host.gemsAt(Arena.breakTiles(i)) - (a.score[i] or 0) <= 0 and now - a.brokeAt < 2500 then return false end
    end
    return true
end
function Arena.finish(side, reason, tag)
    local a, b = App.state.btk.auto, App.state.btk
    b.winner = side
    a.asking, a.extra, a.btk1, a.ready = nil, false, nil, false
    local wi = side == "Left" and 1 or 2
    if reason then
        App.alert(reason)
    else
        App.alert(string.format("%s: P1 %d(gems) - P2 %d(gems) => %s wins", App.prefs.BTKMode == 2 and "BJ" or "BTK",
            a.score[1], a.score[2], Arena.seatName(wi)))
    end
    Ui.chat.sendRaw("`2WINNER: " .. Ui.chat.name(Arena.seatName(wi)) .. (tag and (" `6" .. tag) or "") .. "`w")
    a.phase = "dropping"
    Arena.host.drop()
end
function Arena.win(i, reason, tag) Arena.finish(i == 1 and "Left" or "Right", reason, tag) end
function Arena.tiebreak()
    local a = App.state.btk.auto
    a.extra, a.asking, a.btk1 = true, nil, nil
    if App.prefs.BTKMode == 2 then
        App.alert("TIE " .. a.score[1] .. "(gems) - " .. a.score[2] .. "(gems)! Both get 1 extra chandelier (closest to 21 wins)")
    else
        App.alert("TIE " .. a.score[1] .. "(gems) - " .. a.score[2] .. "(gems)! Placing 1 extra chandelier each (higher wins)")
    end
    Arena.host.later({ 1, 2 })
end
function Arena.closest(s1, s2)
    local over1, over2 = s1 > 21, s2 > 21
    if over1 ~= over2 then return over1 and 2 or 1 end
    local d1, d2 = math.abs(21 - s1), math.abs(21 - s2)
    if d1 == d2 then return nil end
    return d1 < d2 and 1 or 2
end
function Arena.tieOrDraw()
    local a = App.state.btk.auto
    local done = true
    for _, i in ipairs(a.who or { 1, 2 }) do if (a.breaks[i] or 0) < 3 then done = false end end
    if done then Arena.tiebreak(); return end
    App.alert("Draw " .. a.score[1] .. "(gems) - " .. a.score[2] .. "(gems). 1 more chandelier each")
    Arena.host.later(a.who or { 1, 2 })
end
function Arena.afterBreak(now)
    local a = App.state.btk.auto
    local s1, s2 = a.score[1], a.score[2]
    if App.prefs.BTKMode == 1 then
        if s1 == s2 then Arena.tiebreak() else Arena.win(s1 > s2 and 1 or 2) end
        return
    end
    if s1 == 21 and s2 ~= 21 then Arena.win(1, "BJ 21! " .. Arena.seatName(1) .. " AUTO WINS!", "(21 AUTO WIN!)"); return end
    if s2 == 21 and s1 ~= 21 then Arena.win(2, "BJ 21! " .. Arena.seatName(2) .. " AUTO WINS!", "(21 AUTO WIN!)"); return end
    if s1 == 21 and s2 == 21 then Arena.tieOrDraw(); return end
    local both = #a.who == 2
    if a.extra or both then
        if a.extra or s1 > 21 or s2 > 21 then
            local w = Arena.closest(s1, s2)
            if w then
                if s1 > 21 and s2 > 21 then
                    Arena.win(w, string.format("BJ (Both 21+): P1 %d(gems) - P2 %d(gems) => %s wins (closest to 21)", s1, s2, Arena.seatName(w)), "(CLOSEST TO 21)")
                else
                    Arena.win(w)
                end
            else
                Arena.tieOrDraw()
            end
            return
        end
    else
        local i = a.who[1]
        if a.score[i] > 21 then Arena.win(3 - i); return end
    end
    if s1 == s2 then Arena.tieOrDraw(); return end
    local lead = s1 > s2 and 1 or 2
    local trail = 3 - lead
    if a.breaks[trail] >= 3 then Arena.win(lead); return end
    if (both or a.who[1] == lead) and a.breaks[lead] < 3 then
        a.asking, a.answer, a.reminded = lead, nil, false
        if a.early and a.early[lead] then
            a.answer, a.nextAt = a.early[lead], now
            return
        end
        App.alert("P" .. lead .. " " .. Arena.seatName(lead) .. " (" .. a.score[lead] .. "(gems)): say STOP (S) or GO (G) - " .. App.prefs.BTKStopWait .. "s")
        a.nextAt = now + App.prefs.BTKStopWait * 1000
    else
        App.alert(Arena.host.autoLabel(trail) .. " has to break")
        Arena.host.later({ trail })
    end
end
Arena.host.AWAY = { grace = 45000, confirm = 1000, range = 5, retry = 4000, tries = 3 }
function Arena.host.findSeat(seat, list)
    for _, pl in ipairs(list) do
        if pl.netid == seat.netid then return pl end
    end
    for _, pl in ipairs(list) do
        local uid = tonumber(pl.userid)
        if (seat.uid and uid == seat.uid) or (not seat.uid and seat.key and Arena.host.plainName(pl.name) == seat.key) then return pl end
    end
    return nil
end
function Arena.host.inSideArea(i, pl)
    local p = Arena.btkPositions()
    local px, py = math.floor(pl.pos.x / 32), math.floor(pl.pos.y / 32)
    local r = Arena.host.AWAY.range
    local function near(t) return t.x > 0 and math.abs(px - t.x) <= r and math.abs(py - t.y) <= r end
    if near({ x = App.prefs["BTKSpot" .. i .. "X"], y = App.prefs["BTKSpot" .. i .. "Y"] }) then return true end
    for _, list in ipairs({ i == 1 and p.b1 or p.b2, i == 1 and p.p1 or p.p2 }) do
        for _, t in ipairs(list) do if near(t) then return true end end
    end
    return false
end
function Arena.host.atDoor(pl)
    local world = tostring(App.state.btk.world)
    if not Arena.host.door or Arena.host.door.world ~= world then
        local ok, tiles = pcall(Client.GetTiles, 0, 0, 100, 160)
        if not ok or type(tiles) ~= "table" then return false end
        for _, t in ipairs(tiles) do
            if t.fg == 6 then Arena.host.door = { world = world, x = t.x, y = t.y }; break end
        end
    end
    local d = Arena.host.door
    if not d or d.world ~= world then return false end
    return math.abs(math.floor(pl.pos.x / 32) - d.x) <= 1 and math.abs(math.floor(pl.pos.y / 32) - d.y) <= 1
end
function Arena.host.gaveUp(i, seat, pl, now)
    local why
    if not pl then
        seat.goneAt = seat.goneAt or now
        if now - seat.goneAt >= Arena.host.AWAY.confirm then why = "left" end
    else
        seat.goneAt = nil
        if not pl.pos or Arena.host.inSideArea(i, pl) then
            seat.inside, seat.outAt = true, nil
        elseif seat.inside then
            seat.outAt = seat.outAt or now
            if Arena.host.atDoor(pl) then why = "respawned"
            elseif now - seat.outAt >= 3000 then why = "walked off" end
        end
    end
    if not why then return end
    App.state.btk.seats[i] = nil
    App.state.btk.auto.stable = 0
    Arena.host.logEvent("P" .. i .. " " .. seat.name .. " " .. why .. " before betting, seat freed")
    App.alert(seat.name .. " " .. why .. ". P" .. i .. " is free, type " .. App.prefs.BTKJoinWord)
end
function Arena.host.needsPlayer(i)
    local a, p = App.state.btk.auto, Arena.btkPositions()
    if a.phase == "bets" then return Arena.host.valueAt(i == 1 and p.b1 or p.b2) > 0 or not a.pull end
    if a.phase ~= "bj" then return false end
    if a.asking then return a.asking == i and not a.answer end
    for _, w in ipairs(a.pending or {}) do if w == i then return true end end
    if a.btk1 then
        for _, t in ipairs(a.btk1.tiles) do
            if t.side == i and (t.placed or t.n < a.btk1.max) then return true end
        end
    elseif a.ready then
        for _, t in ipairs(a.targets) do
            if t.side == i and not Arena.chandBroken(t) then return true end
        end
    end
    return false
end
function Arena.host.watchSeats(now)
    local a, b = App.state.btk.auto, App.state.btk
    local dt = now - (a.watchAt or now)
    a.watchAt = now
    if a.phase ~= "bets" and a.phase ~= "bj" then return false end
    local ok, list = pcall(Client.GetPlayers)
    if not ok or type(list) ~= "table" then return false end
    local cfg, hold = Arena.host.AWAY, false
    for i = 1, 2 do
        local seat = b.seats[i]
        if seat and seat.netid then
            local pl = Arena.host.findSeat(seat, list)
            local p = Arena.btkPositions()
            if a.pull and a.phase == "bets" and Arena.host.valueAt(i == 1 and p.b1 or p.b2) == 0 then
                if pl then
                    seat.netid, seat.uid = pl.netid, seat.uid or tonumber(pl.userid)
                    local key = Arena.host.plainName(pl.name)
                    if key ~= "" then seat.key = key end
                end
                Arena.host.gaveUp(i, seat, pl, now)
            elseif pl then
                if pl.netid ~= seat.netid then
                    seat.netid, seat.inside, seat.pulls = pl.netid, false, 0
                    seat.rejoined = true
                end
                seat.uid = seat.uid or tonumber(pl.userid)
                local key = Arena.host.plainName(pl.name)
                if key ~= "" then seat.key = key end
                if seat.goneAt then
                    if seat.told then App.alert(seat.name .. " is back, round continues") end
                    Arena.host.logEvent("P" .. i .. " " .. seat.name .. " is back")
                    seat.goneAt, seat.told = nil, nil
                end
                if pl.pos then
                    if Arena.host.inSideArea(i, pl) then
                        seat.inside, seat.outAt, seat.pulls, seat.rejoined, seat.warned = true, nil, 0, false, false
                    elseif (seat.inside or seat.rejoined) and a.phase == "bj" and Arena.host.needsPlayer(i) then
                        seat.outAt = seat.outAt or now
                        if now - seat.outAt >= cfg.confirm or Arena.host.atDoor(pl) then
                            if a.pull and (seat.pulls or 0) < cfg.tries then
                                if not b.busy and (not seat.pulledAt or now - seat.pulledAt >= cfg.retry) then
                                    seat.pulls, seat.pulledAt = (seat.pulls or 0) + 1, now
                                    Arena.host.pullBack(i, seat)
                                end
                            elseif not seat.warned then
                                seat.warned = true
                                App.alert("`c" .. seat.name .. " respawned or walked off, get back to P" .. i)
                            end
                        end
                    else
                        seat.outAt = nil
                    end
                end
            else
                seat.goneAt = seat.goneAt or now
                local gone = now - seat.goneAt
                if gone >= cfg.confirm and Arena.host.needsPlayer(i) then
                    hold = true
                    if not seat.told then
                        seat.told = true
                        App.alert(seat.name .. " left. Waiting " .. (cfg.grace // 1000) .. "s for them to come back")
                        Arena.host.logEvent("P" .. i .. " " .. seat.name .. " left, waiting")
                    end
                    if gone >= cfg.grace then
                        if a.phase == "bj" and a.asking == i then
                            a.answer, a.nextAt, hold = "stop", 0, false
                            App.alert("P" .. i .. " did not come back, counted as STOP")
                        else
                            Arena.host.autoStop("`c" .. seat.name .. " did not come back. Auto host paused, bets are kept for you to settle.")
                        end
                    end
                end
            end
        end
    end
    if hold and dt > 0 then
        a.nextAt = (a.nextAt or now) + dt
        if a.placedAt then a.placedAt = a.placedAt + dt end
        if a.btk1 then
            a.btk1.startedAt = a.btk1.startedAt + dt
            for _, t in ipairs(a.btk1.tiles) do t.at = t.at + dt end
        end
    end
    return hold
end
function Arena.host.pullBack(i, seat)
    local x, y = App.prefs["BTKSpot" .. i .. "X"], App.prefs["BTKSpot" .. i .. "Y"]
    Arena.host.logEvent("Pulling back P" .. i .. " " .. seat.name)
    Arena.host.run("Pull", {
        function() return World.goTo(x, y) end,
        function()
            Tracker.reply("dialog_name|popup\nnetID|" .. seat.netid .. "|\nbuttonClicked|pull")
            return 900
        end,
        Arena.host.centerStep(),
    })
end
function Arena.host.autoTick(now)
    local a, b = App.state.btk.auto, App.state.btk
    if a.on and a.joinQ and #a.joinQ > 0 then Arena.host.processJoins() end
    if not a.on then a.watchAt = nil; return end
    if now >= (a.seatCheckAt or 0) then
        a.seatCheckAt = now + 150
        a.seatHold = Arena.host.watchSeats(now)
    end
    if a.seatHold then return end
    if not a.on or b.busy or App.state.cvBusy or Bank.phone.autoRunning() then return end
    if a.phase == "bj" and a.ready and App.prefs.BTKMode == 2 and not a.asking and not a.pending and now >= (a.next21At or 0) then
        a.next21At = now + 100
        local w21 = Arena.host.checkInstant21(now, a.who or { 1, 2 })
        if w21 then
            a.ready = false
            a.score = { Arena.host.gemsAt(Arena.breakTiles(1)), Arena.host.gemsAt(Arena.breakTiles(2)) }
            a.score[w21] = 21
            Arena.win(w21, "BJ 21! " .. Arena.seatName(w21) .. " AUTO WINS!", "(21 AUTO WIN!)")
            return
        end
    end
    if a.phase == "bj" and a.asking and not a.answer then
        if #Ui.chat.q > 0 then a.nextAt = now + App.prefs.BTKStopWait * 1000 end
        local seat = b.seats[a.asking]
        if seat and not seat.goneAt and not a.reminded and a.nextAt - now <= App.prefs.BTKStopWait * 500 then
            a.reminded = true
            App.alert("P" .. a.asking .. ": " .. math.max(1, math.floor((a.nextAt - now) / 1000)) .. "s left, say STOP or GO")
        end
    end
    if now < a.nextAt then return end
    a.nextAt = now + ((a.btk1 or (a.phase == "bj" and a.ready)) and 100 or 200)
    local p = Arena.btkPositions()
    if a.phase == "start" then
        a.phase, b.seats = "bets", {}
        Arena.host.run("Center", { Arena.host.centerStep() })
        App.alert(a.pull and ("Type " .. App.prefs.BTKJoinWord .. " to play " .. (App.prefs.BTKMode == 2 and "BJ" or "BTK"))
            or ("Get on the bet tiles to play " .. (App.prefs.BTKMode == 2 and "BJ" or "BTK")))
    elseif a.phase == "bets" then
        local v1, v2 = Arena.host.valueAt(p.b1), Arena.host.valueAt(p.b2)
        if a.pull then
            for i = 1, 2 do
                local seat, v = b.seats[i], i == 1 and v1 or v2
                if seat and v == 0 and (not Arena.playerHere(seat.netid) or now - (seat.at or now) > 90000) then
                    Arena.host.logEvent("P" .. i .. " seat freed (" .. seat.name .. ") - left or never bet")
                    b.seats[i] = nil
                    App.alert("P" .. i .. " is free again. Type " .. App.prefs.BTKJoinWord)
                end
            end
            if not (b.seats[1] and b.seats[2]) then a.stable = 0; return end
        end
        if v1 > 0 and v1 == v2 then a.stable = a.stable + 1 else a.stable = 0 end
        if v1 > 0 and v2 > 0 and v1 ~= v2 then
            a.unequal = a.unequal + 1
            if a.unequal == 8 then App.alert("`cBets are not equal. P1 " .. Arena.host.fmt(v1) .. " vs P2 " .. Arena.host.fmt(v2)) end
        else a.unequal = 0 end
        if a.stable >= 3 then
            a.stable = 0
            Arena.host.take(); a.phase = "taken"
        end
    elseif a.phase == "taken" then
        if b.prize <= 0 then a.phase, a.nextAt = "bets", now + 4000; return end
        if not a.pull then
            b.seats = { { netid = b.id1, name = b.n1 ~= "nil" and b.n1 or "P1" }, { netid = b.id2, name = b.n2 ~= "nil" and b.n2 or "P2" } }
        end
        b.n1, b.n2 = Arena.seatName(1), Arena.seatName(2)
        a.score, a.breaks = { 0, 0 }, { 0, 0 }
        a.asking, a.answer, a.extra, a.pending, a.btk1, a.hit21At = nil, nil, false, nil, nil, {}
        a.phase = "bj"
        Arena.startBreak({ 1, 2 })
    elseif a.phase == "bj" then
        if a.pending then
            local who = a.pending
            a.pending = nil
            Arena.startBreak(who)
            return
        end
        if a.asking then
            local lead = a.asking
            a.asking = nil
            if a.answer == "go" then
                App.alert("P" .. lead .. " says GO! 1 more chandelier for both players...")
                Arena.host.later({ 1, 2 })
            else
                App.alert("P" .. lead .. " STOPS on " .. a.score[lead] .. "(gems). " .. Arena.host.autoLabel(3 - lead) .. " has to break")
                Arena.host.later({ 3 - lead })
            end
            return
        end
        if not Arena.breakDone(now) then return end
        a.ready = false
        local wasBtk1 = (a.btk1 ~= nil)
        a.btk1 = nil
        for _, i in ipairs(a.who) do
            local old = a.score[i]
            a.score[i] = Arena.host.gemsAt(Arena.breakTiles(i))
            if a.score[i] - old <= 0 then App.alert("P" .. i .. ": the chandelier broke but no gems came out") end
            a.breaks[i] = a.breaks[i] + (wasBtk1 and 3 or 1)
        end
        if App.prefs.BTKMode == 2 and not a.extra then
            App.alert(string.format("P1 R%d: %d(gems) - P2 R%d: %d(gems)", a.breaks[1], a.score[1], a.breaks[2], a.score[2]))
        else
            App.alert("P1 " .. Arena.seatName(1) .. " " .. a.score[1] .. "(gems) - P2 " .. Arena.seatName(2) .. " " .. a.score[2] .. "(gems)")
        end
        Arena.host.worldLog(string.format("Gems out: %s %d (break %d) - %s %d (break %d)", Arena.seatName(1), a.score[1], a.breaks[1], Arena.seatName(2), a.score[2], a.breaks[2]))
        Arena.afterBreak(now)
    elseif a.phase == "dropping" then
        if b.prize == 0 and (b.p1 or 0) == 0 then
            a.phase = "start"
        else Arena.host.autoStop("`cThe drop did not finish. Auto host paused, check your backpack.") end
    end
end
function Arena.host.match()
    local b = App.state.btk
    b.m = b.m or { score = { 0, 0 }, rounds = { 0, 0 }, next = { 1, 2 }, hit21At = {} }
    return b.m
end
function Arena.host.roundLabel(m, i)
    if m.tie then return "P" .. i .. " TIE BREAKER" end
    local r = m.rounds[i] + 1
    return "P" .. i .. " R" .. r .. (r == 3 and " (LAST ROUND)" or "")
end
function Arena.host.place(who)
    local b, m = App.state.btk, Arena.host.match()
    if b.busy or m.pending then return end
    if b.ch.active then Arena.chandStop() end
    if App.owned(Arena.CHAND_ID) < #who then App.alert("`cNot enough chandeliers in your inventory."); return end
    local steps = { Arena.host.centerStep() }
    for _, i in ipairs(who) do
        local t = Arena.breakTiles(i)[1]
        if not t then App.alert("`cSet the break tile for P" .. i .. " first."); return end
        steps[#steps + 1] = function()
            if Arena.chandTileEmpty(t) then
                SendPacketRaw(false, { type = 3, value = Arena.CHAND_ID, px = t.x, py = t.y, x = t.x * 32, y = t.y * 32 })
            end
            return 120
        end
    end
    local placeTiles = {}
    for _, i in ipairs(who) do placeTiles[#placeTiles + 1] = Arena.breakTiles(i)[1] end
    steps[#steps + 1] = Arena.host.confirmChands(placeTiles, 1800)
    steps[#steps + 1] = function()
        local names = {}
        for _, i in ipairs(who) do
            if Arena.chandTileEmpty(Arena.breakTiles(i)[1]) then
                App.alert("`cP" .. i .. " chandelier did not place. Press Chandeliers again."); return "stop"
            end
            names[#names + 1] = Arena.host.roundLabel(m, i)
        end
        m.pending, m.next, m.hit21At = who, nil, {}
        App.alert(table.concat(names, " and ") .. ": break now")
        return 0
    end
    Arena.host.run("Chandeliers", steps)
end
function Arena.host.manualNext()
    local b = App.state.btk
    if b.auto.on then App.alert("`cAuto host is running."); return end
    if (b.prize or 0) <= 0 then App.alert("`cTake the bets first."); return end
    if b.winner then App.alert("`cWe have a winner, drop the prize."); return end
    local m = Arena.host.match()
    if m.pending then App.alert("`cCheck the gems for this round first."); return end
    if m.ask then Arena.host.bjGo(); return end
    Arena.host.place(m.next or { 1, 2 })
end
function Arena.host.bjGo()
    local b, a = App.state.btk, App.state.btk.auto
    if App.prefs.BTKMode ~= 2 then App.alert("`cSwitch to BJ mode first (/btk)."); return end
    if a.on then
        if a.asking then a.answer = "go"; a.nextAt = 0; return end
        App.alert("`cAuto Host is not currently asking anyone to stop or go."); return
    end
    local m = b.m
    if b.busy then App.alert("`cWait for the running action to finish."); return end
    if not m or not m.ask then
        if (b.prize or 0) > 0 and not b.winner and m and not m.pending and m.next then
            Arena.host.place(m.next); return
        end
        App.alert("`cNobody is being asked to stop or go."); return
    end
    local i = m.ask
    m.ask = nil
    App.alert("P" .. i .. " says GO! 1 more chandelier for both players...")
    Arena.host.place({ 1, 2 })
end
function Arena.host.bjStop()
    local b, a = App.state.btk, App.state.btk.auto
    if App.prefs.BTKMode ~= 2 then App.alert("`cSwitch to BJ mode first (/btk)."); return end
    if a.on then
        if a.asking then a.answer = "stop"; a.nextAt = 0; return end
        App.alert("`cAuto Host is not currently asking anyone to stop or go."); return
    end
    local m = b.m
    if b.busy or not m or not m.ask then App.alert("`cNobody is being asked to stop or go."); return end
    local i = m.ask
    m.ask, m.next = nil, { 3 - i }
    App.alert("P" .. i .. " STOPS on " .. m.score[i] .. ". " .. Arena.host.roundLabel(m, 3 - i) .. " has to break")
    App.later(1200, function()
        if App.state.btk.m == m and not App.state.btk.auto.on and (b.prize or 0) > 0 and not m.pending and not b.winner and not b.busy then
            Arena.host.place({ 3 - i })
        end
    end)
end
function Arena.host.stand() Arena.host.bjStop() end
function Arena.host.winRound(i, reason, tag)
    local b, m = App.state.btk, Arena.host.match()
    if b.ch.active then Arena.chandStop() end
    b.winner = i == 1 and "Left" or "Right"
    m.next, m.ask, m.pending = nil, nil, nil
    if reason then
        App.alert(reason .. " Drop the prize")
    else
        App.alert("P" .. i .. " wins " .. m.score[i] .. "(gems) vs " .. m.score[3 - i] .. "(gems). Drop the prize")
    end
    local nm = i == 1 and b.n1 or b.n2
    Ui.chat.sendRaw("`2WINNER: " .. ((nm and nm ~= "nil") and Ui.chat.name(nm) or ("P" .. i)) .. (tag and (" `6" .. tag) or "") .. "`w")
    Arena.host.worldLog(string.format("Gems counted: P1 %d - P2 %d => P%d wins", m.score[1], m.score[2], i))
end
function Arena.host.tieRound()
    local b, m = App.state.btk, Arena.host.match()
    m.tie, m.next, m.ask = true, { 1, 2 }, nil
    if App.prefs.BTKMode == 2 then
        App.alert("TIE " .. m.score[1] .. "(gems) - " .. m.score[2] .. "(gems)! Both get 1 extra chandelier (closest to 21 wins)")
    else
        App.alert("TIE " .. m.score[1] .. "(gems) - " .. m.score[2] .. "(gems)! Placing 1 extra chandelier each (higher wins)")
    end
    App.later(700, function()
        if App.state.btk.m == m and (b.prize or 0) > 0 and not m.pending and not b.winner then Arena.host.place({ 1, 2 }) end
    end)
end
function Arena.host.tieOrDraw(who)
    local b, m = App.state.btk, App.state.btk.m
    local done = true
    for _, i in ipairs(who) do if (m.rounds[i] or 0) < 3 then done = false end end
    if done then Arena.host.tieRound(); return end
    m.next, m.ask = who, nil
    App.alert("Draw " .. m.score[1] .. "(gems) - " .. m.score[2] .. "(gems). 1 more chandelier each")
    App.later(700, function()
        if b.m == m and (b.prize or 0) > 0 and not m.pending and not b.winner then Arena.host.place(who) end
    end)
end
function Arena.host.judge(who)
    local m = App.state.btk.m
    local s1, s2 = m.score[1], m.score[2]
    if App.prefs.BTKMode == 1 then
        if s1 == s2 then Arena.host.tieRound() else Arena.host.winRound(s1 > s2 and 1 or 2) end
        return
    end
    if s1 == 21 and s2 ~= 21 then Arena.host.winRound(1, "BJ 21! P1 AUTO WINS!", "(21 AUTO WIN!)"); return end
    if s2 == 21 and s1 ~= 21 then Arena.host.winRound(2, "BJ 21! P2 AUTO WINS!", "(21 AUTO WIN!)"); return end
    if s1 == 21 and s2 == 21 then Arena.host.tieOrDraw(who); return end
    if m.tie or s1 > 21 or s2 > 21 then
        local w = Arena.closest(s1, s2)
        if w then
            if s1 > 21 and s2 > 21 then
                Arena.host.winRound(w, string.format("BJ (Both 21+): P1 %d(gems) - P2 %d(gems) => P%d wins (closest to 21).", s1, s2, w), "(CLOSEST TO 21)")
            else
                Arena.host.winRound(w)
            end
        else
            Arena.host.tieOrDraw(who)
        end
        return
    end
    local nextWho
    if s1 == s2 then Arena.host.tieOrDraw(who); return
    else
        local lead = s1 > s2 and 1 or 2
        local trail = 3 - lead
        if m.rounds[trail] >= 3 then Arena.host.winRound(lead); return end
        if (#who == 2 or who[1] == lead) and m.rounds[lead] < 3 then
            m.ask, m.next = lead, nil
            App.alert("P" .. lead .. " (" .. m.score[lead] .. "(gems)): STOP or GO? (Player can type stop/go, or use /bjstop /bjgo)")
            return
        end
        nextWho = { trail }
    end
    m.next = nextWho
    local names = {}
    for _, i in ipairs(nextWho) do names[#names + 1] = Arena.host.roundLabel(m, i) end
    if s1 == s2 and #nextWho == 2 then
        App.alert("Draw " .. s1 .. "(gems) - " .. s2 .. "(gems). 1 more chandelier each")
        local b = App.state.btk
        App.later(700, function()
            if b.m == m and (b.prize or 0) > 0 and not m.pending and not b.winner then Arena.host.place({ 1, 2 }) end
        end)
        return
    end
    App.alert(table.concat(names, " and ") .. " next")
end
function Arena.host.bj21Tick(now)
    local b = App.state.btk
    if App.prefs.BTKMode ~= 2 or b.auto.on or b.busy or (b.prize or 0) <= 0 or b.winner then return end
    if now < (Arena.host.next21Check or 0) then return end
    Arena.host.next21Check = now + 100
    local m = Arena.host.match()
    m.hit21At = m.hit21At or {}
    local who = m.pending or { 1, 2 }
    if m.pending then
        local all = true
        for _, i in ipairs(m.pending) do
            for _, t in ipairs(Arena.breakTiles(i)) do if not Arena.chandBroken(t) then all = false end end
        end
        if not all then m.brokeSince = nil
        else
            m.brokeSince = m.brokeSince or now
            if now - m.brokeSince >= 1200 and not m.zeroQueued then
                m.brokeSince = nil
                Arena.host.check()
                return
            end
        end
    end
    local ready21 = {}
    for _, i in ipairs(who) do
        local tiles = Arena.breakTiles(i)
        local broken = (#tiles > 0)
        for _, t in ipairs(tiles) do if not Arena.chandBroken(t) then broken = false; break end end
        local g = broken and Arena.host.gemsAt(tiles) or 0
        if broken and g == 21 then
            m.hit21At[i] = m.hit21At[i] or now
            if now - m.hit21At[i] >= 350 then ready21[#ready21 + 1] = i end
        else
            m.hit21At[i] = nil
        end
    end
    if #ready21 == 1 then
        local w = ready21[1]
        local other = 3 - w
        if Arena.host.gemsAt(Arena.breakTiles(other)) == 21 then return end
        m.score = { Arena.host.gemsAt(Arena.breakTiles(1)), Arena.host.gemsAt(Arena.breakTiles(2)) }
        m.score[w] = 21
        Arena.host.winRound(w, "BJ 21! P" .. w .. " AUTO WINS!", "(21 AUTO WIN!)")
    end
end
function Arena.host.bjStatusText()
    if App.prefs.BTKMode ~= 2 then return "Mode: BTK (" .. App.prefs.BTKChandTiles .. " tile" .. (App.prefs.BTKChandTiles == 1 and " x3" or "s") .. ")" end
    local a, m = App.state.btk.auto, App.state.btk.m
    if a.on and a.asking then
        return "BJ ASKING P" .. a.asking .. " (" .. tostring(a.score and a.score[a.asking] or 0) .. "): STOP or GO?"
    elseif m and m.ask then
        return "BJ ASKING P" .. m.ask .. " (" .. tostring(m.score and m.score[m.ask] or 0) .. "): STOP or GO?"
    end
    return "Mode: BJ (Stop & Go, 21 = instant win)"
end
function Arena.host.check()
    local b = App.state.btk
    if b.auto.on then App.alert("`cAuto host is running."); return end
    if b.busy then App.alert("`cWait for the running action to finish first."); return end
    if (b.prize or 0) <= 0 then App.alert("`cTake the bets first, no round is running."); return end
    if b.winner then App.alert("`cAlready checked, drop the prize."); return end
    local m = Arena.host.match()
    local bj = App.prefs.BTKMode == 2
    if not bj and not m.tie and App.prefs.BTKChandTiles == 1 and b.ch.active and not b.ch.done then
        App.alert("`cWait, not all 3 chandeliers per player have been placed and broken yet."); return
    end
    local who = m.pending
    if (bj or m.tie) and not who then App.alert("`cPress Chandeliers first."); return end
    who = who or { 1, 2 }
    local s1 = Arena.host.gemsAt(Arena.breakTiles(1))
    local s2 = Arena.host.gemsAt(Arena.breakTiles(2))
    if bj then
        local b1, b2 = (#Arena.breakTiles(1) > 0), (#Arena.breakTiles(2) > 0)
        for _, t in ipairs(Arena.breakTiles(1)) do if not Arena.chandBroken(t) then b1 = false end end
        for _, t in ipairs(Arena.breakTiles(2)) do if not Arena.chandBroken(t) then b2 = false end end
        if b1 and s1 == 21 and s2 ~= 21 then m.score = { s1, s2 }; Arena.host.winRound(1, "BJ 21! P1 AUTO WINS!", "(21 AUTO WIN!)"); return end
        if b2 and s2 == 21 and s1 ~= 21 then m.score = { s1, s2 }; Arena.host.winRound(2, "BJ 21! P2 AUTO WINS!", "(21 AUTO WIN!)"); return end
    end
    for _, i in ipairs(who) do
        for _, t in ipairs(Arena.breakTiles(i)) do
            if not Arena.chandBroken(t) then App.alert("`cWait, P" .. i .. " has not broken yet."); return end
        end
    end
    local now, zero = Script.GetTime(), false
    for _, i in ipairs(who) do if (i == 1 and s1 or s2) - m.score[i] <= 0 then zero = true end end
    if zero then
        m.zeroAt = m.zeroAt or now
        if now - m.zeroAt < 1500 then
            if not m.zeroQueued then
                m.zeroQueued = true
                App.alert("Broken. Waiting a moment for gems, will count automatically...")
                App.later(1600, function() m.zeroQueued = nil; if App.state.btk.m == m and not App.state.btk.winner then Arena.host.check() end end)
            end
            return
        end
    end
    m.zeroAt, m.zeroQueued = nil, nil
    if b.ch.active then Arena.chandStop() end
    m.score = { s1, s2 }
    if not m.tie then for _, i in ipairs(who) do m.rounds[i] = m.rounds[i] + 1 end end
    m.pending = nil
    if bj and not m.tie then
        App.alert(string.format("P1 R%d: %d(gems) - P2 R%d: %d(gems)", m.rounds[1], s1, m.rounds[2], s2))
    else
        App.alert(string.format("P1 %d(gems) - P2 %d(gems)", s1, s2))
    end
    Arena.host.judge(who)
end
function Arena.host.cvStep(st)
    return function()
        if st.stop then return 0 end
        local src
        for _, id in ipairs({ Arena.BTK_WL, Arena.BTK_DL, Arena.BTK_BLUE }) do
            if App.owned(id) >= 100 then src = id; break end
        end
        if not src then st.stop = true; return 0 end
        local phone
        if src == Arena.BTK_DL then
            local phoneAt, noPhone = Arena.host.phoneInfo()
            if noPhone then App.print("`4No telephone nearby to convert DL."); st.stop = true; return 0 end
            phone = phoneAt
        end
        local have = App.owned(src)
        Arena.host.compressSend(src, phone)
        st.did = true
        App.print("`2Converted 100 " .. Arena.host.NAMES[src] .. " up one step")
        return { untilFn = function() return App.owned(src) < have end, timeout = 2500, after = 150,
                 finish = function() if App.owned(src) >= have then st.stop = true end end }
    end
end
function Arena.host.runCV(silent)
    if App.state.cvBusy then return end
    local b = App.state.btk
    if b.busy or App.state.cmdBusy then
        if not silent then App.print("`4Wait for the running host action to finish first.") end
        return
    end
    App.state.cvBusy = true
    local st, steps = { stop = false, did = false }, {}
    for _ = 1, 80 do steps[#steps + 1] = Arena.host.cvStep(st) end
    World.runSeq(steps, function()
        App.state.cvBusy = false
        Bank.phone.autoUntil = Script.GetTime() + 1500
        if not silent and not st.did then App.print("Nothing to convert.") end
    end)
end
Gems = { last = {}, changedAt = {}, announced = {}, nextAt = 0, SETTLE = 250 }
function Gems.groups()
    local g = {}
    local p1, p2 = Arena.breakTiles(1), Arena.breakTiles(2)
    if #p1 > 0 then g[#g + 1] = { name = "Left",  tiles = p1 } end
    if #p2 > 0 then g[#g + 1] = { name = "Right", tiles = p2 } end
    return g
end
function Gems.pop(name, total)
    local me = Social.self()
    if me and me.netid then
        pcall(SendVariantList, { [0] = "OnTalkBubble", [1] = me.netid,
            [2] = "`5" .. name .. ": `6" .. total .. " `5gems", [3] = 0, [4] = 1 })
    end
    local extra = ""
    if App.prefs.BTKMode == 2 then
        if total == 21 then extra = " - 21!" elseif total > 21 then extra = " - over 21" end
    end
    App.alert(name .. ": " .. total .. "(gems)" .. extra)
end
function Gems.tick(now)
    if not App.prefs.GemPop or not App.state.authorized or now < Gems.nextAt then return end
    Gems.nextAt = now + 80
    local groups = Gems.groups()
    if #groups == 0 then return end
    for _, g in ipairs(groups) do
        local key = g.name
        local total = Arena.host.gemsAt(g.tiles)
        local prev = Gems.last[key] or 0
        if total ~= prev then Gems.last[key], Gems.changedAt[key] = total, now end
        local shown = Gems.announced[key] or 0
        if total == 0 then
            Gems.announced[key] = 0
        elseif total < shown then
            Gems.announced[key] = total
        elseif total > shown and now - (Gems.changedAt[key] or now) >= Gems.SETTLE then
            Gems.announced[key] = total
            Gems.pop(key, total)
        end
    end
end
Shopper = { world = "SHOPY", x = 113, y = 145, count = 250, item = Arena.CHAND_ID, active = false, gen = 0 }
function Shopper.stop(msg)
    Shopper.active, Shopper.waiting, Shopper.gen = false, false, Shopper.gen + 1
    if msg then App.alert(msg) end
end
function Shopper.onDialog(d)
    if not Shopper.active or not Shopper.waiting or type(d) ~= "string" then return false end
    if not (d:find("vending", 1, true) or d:find("DigiVend", 1, true)) then return false end
    Shopper.waiting = false
    local lines, seen = { "dialog_name|vending" }, {}
    for k, v in d:gmatch("embed_data|([^|\n]*)|([^\n]*)") do
        lines[#lines + 1] = k .. "|" .. v .. "|"; seen[k] = true
    end
    if not seen.tilex then lines[#lines + 1] = "tilex|" .. Shopper.x .. "|" end
    if not seen.tiley then lines[#lines + 1] = "tiley|" .. Shopper.y .. "|" end
    if not seen.expectitem then lines[#lines + 1] = "expectitem|" .. Shopper.item end
    lines[#lines + 1] = (d:match("add_text_input|([^|\n]*)|") or "buycount") .. "|" .. Shopper.count
    for name in d:gmatch("add_button|([^|\n]*)|") do
        local n = name:lower()
        if n:find("buy", 1, true) or n:find("purchase", 1, true) then lines[#lines + 1] = "buttonClicked|" .. name; break end
    end
    local body = table.concat(lines, "\n")
    Shopper.state, Shopper.at = "verify", Script.GetTime() + 2500
    App.later(150, function() Tracker.reply(body) end)
    return true
end
function Shopper.tick(gen)
    if gen ~= Shopper.gen or not Shopper.active then return end
    local now = Script.GetTime()
    local st = Shopper.state
    if st == "join" then
        if Arena.host.rawWorld() ~= Shopper.world then
            pcall(SendPacket, 3, "action|join_request\nname|" .. Shopper.world .. "\ninvitedWorld|0")
        end
        Shopper.state, Shopper.at, Shopper.timeout = "wait_world", now + 1000, now + 25000
    elseif st == "wait_world" then
        if Arena.host.rawWorld() == Shopper.world and Social.self() then Shopper.state, Shopper.at = "walk", now + 1500
        elseif now > Shopper.timeout then return Shopper.stop("`4Buy Chandeliers: could not enter " .. Shopper.world .. ".") end
    elseif st == "walk" then
        local spots = { { Shopper.x, Shopper.y + 1 }, { Shopper.x - 1, Shopper.y }, { Shopper.x + 1, Shopper.y }, { Shopper.x, Shopper.y - 1 }, { Shopper.x, Shopper.y } }
        local W, H = World.pfWorld()
        local cache = {}
        for _, t in ipairs(spots) do
            if W and Walker.open(t[1], t[2], W, H, cache) then pcall(FlyPath, t[1], t[2], Walker.flySpeed); break end
        end
        Shopper.state, Shopper.at, Shopper.timeout = "wait_walk", now + 500, now + 12000
    elseif st == "wait_walk" then
        local x, y = World.tilePosAny()
        if (x and math.abs(x - Shopper.x) <= 3 and math.abs(y - Shopper.y) <= 3) or now > Shopper.timeout then
            Shopper.state, Shopper.at, Shopper.tries = "punch", now + 300, 0
        end
    elseif st == "punch" then
        Shopper.tries = Shopper.tries + 1
        if Shopper.tries > 3 then return Shopper.stop("`4Buy Chandeliers: DigiVend did not open. Check range/coords.") end
        Shopper.waiting = true
        local me = Social.self()
        local px = me and tonumber(me.pos and me.pos.x) or Shopper.x * 32
        local py = me and tonumber(me.pos and me.pos.y) or Shopper.y * 32
        pcall(SendPacketRaw, false, { type = 3, value = 18, px = Shopper.x, py = Shopper.y, x = px, y = py })
        Shopper.state, Shopper.at = "punch", now + 2500
    elseif st == "verify" then
        local got = App.owned(Shopper.item) - Shopper.before
        if got > 0 then return Shopper.stop("`2Bought `w" .. got .. " `2Chandeliers. Total: `w" .. App.owned(Shopper.item) .. "`2.") end
        return Shopper.stop("`4Buy Chandeliers: nothing was bought. Check locks/stock.")
    end
    App.later(math.max(50, (Shopper.at or now) - now), function() Shopper.tick(gen) end)
end
function Shopper.start()
    if Shopper.active then return Shopper.stop("Buy Chandeliers cancelled.") end
    if App.state.btk.auto.on or App.state.btk.busy or App.state.btk.ch.active then App.alert("`4Stop the auto host and chandelier manager first."); return end
    Shopper.active, Shopper.waiting, Shopper.state, Shopper.at = true, false, "join", 0
    Shopper.gen, Shopper.before = Shopper.gen + 1, App.owned(Shopper.item)
    App.alert("Buying " .. Shopper.count .. " Chandeliers in " .. Shopper.world .. "...")
    local gen = Shopper.gen
    App.later(0, function() Shopper.tick(gen) end)
end
function Arena.host.bankSync(d)
    local n = d:match("You have ([%d,]+) BGLs in the Bank") or d:match("Blue Gem Locks in the Bank:%s*`?%$?([%d,]+)")
    if not n then return end
    if d:find("'s Inventory", 1, true) then
        local owner = Social.auto.key(d:match("add_label_with_icon|big|(.-)``'s Inventory") or "")
        local me = Social.self()
        if not me or owner ~= Social.auto.key(me.name) then return end
    end
    App.state.bank = tonumber((n:gsub(",", ""))) or App.state.bank
end
function Bank.bglEquiv() return App.owned(7188) + App.owned(11550) * 100 end
function Tracker.signDialogText(d)
    if not (d:find("end_dialog|sign_edit", 1, true) or d:lower():find("write on this sign", 1, true)) then return nil end
    return d:match("add_text_input|[^|\n]*|[^|\n]*|([^|\n]*)|")
end
function Tracker.inventoryBalance(d)
    local function num(v) return tonumber((tostring(v or "0"):gsub(",", ""))) or 0 end
    local function amt(id) return num(d:match("|" .. id .. "|([%d,]+)|")) end
    local owner = Util.clip(Social.plain(d:match("add_label_with_icon|big|(.-)``'s Inventory") or "Unknown"))
    local bank = num(d:match("Blue Gem Locks in the Bank:%s*`?%$?([%d,]+)"))
    local black, blue, dl, wl = amt(11550), amt(7188) + bank, amt(1796), amt(242)
    local bl = black + math.floor(blue / 100) + math.floor(dl / 10000) + math.floor(wl / 1000000)
    local bg = (blue % 100) + math.floor(dl / 100) + math.floor(wl / 10000)
    local dd = (dl % 100) + math.floor(wl / 100)
    local ww = wl % 100
    return string.format("`w%s's Balance: `s%d BlackGL `e%d BGL `c%d DL `9%d WL", owner, bl, bg, dd, ww)
end
function World.showXYTick()
    if not App.state.showXY then return end
    local x, y = World.tilePosAny()
    if not x then return end
    Panel.overlay("XY: (" .. x .. ", " .. y .. ")")
end
Bank.phone.AUTO_RADIUS = 8
function Bank.phone.findAll(radius, limit)
    local px, py = World.tilePos()
    if not px then return {} end
    local x0, y0 = math.max(px - radius, 0), math.max(py - radius, 0)
    local ok, tiles = pcall(Client.GetTiles, x0, y0, px + radius - x0 + 1, py + radius - y0 + 1)
    if not ok or type(tiles) ~= "table" then return {} end
    local list = {}
    for _, t in ipairs(tiles) do
        if type(t) == "table" and t.fg == Bank.phone.ID and tonumber(t.x) and tonumber(t.y) then
            local d = math.max(math.abs(t.x - px), math.abs(t.y - py))
            if d <= radius then list[#list + 1] = { x = t.x, y = t.y, d = d } end
        end
    end
    table.sort(list, function(a, b) if a.d ~= b.d then return a.d < b.d end if a.x ~= b.x then return a.x < b.x end return a.y < b.y end)
    for i = #list, limit + 1, -1 do list[i] = nil end
    return list
end
function Bank.phone.autoConvert(label, picked)
    if not App.prefs.AutoCVLocks or Bank.phone.autoRunning() then return end
    local spec
    if label == "World Lock" then spec = { id = Bank.lockId(Bank.lockByKey("wl")), from = "WL", to = "DL", kind = "raw" }
    elseif label == "Diamond Lock" then spec = { id = Bank.lockId(Bank.lockByKey("dl")), from = "DL", to = "BGL", kind = "phone" }
    elseif label == "Blue Gem Lock" then spec = { id = Bank.lockId(Bank.lockByKey("bgl")), from = "BGL", to = "Black GL", kind = "bgl" }
    else return end
    Bank.phone.autoUntil = Script.GetTime() + 15000
    local done = 0
    local cycleSteps
    local function attempt(cands, i)
        return function()
            local before = App.owned(spec.id)
            if before < 100 then return "stop" end
            if spec.kind == "raw" then SendPacketRaw(false, { type = 10, value = 242 })
            elseif spec.kind == "bgl" then Tracker.reply("dialog_name|info_box\nbuttonClicked|make_bgl")
            else Bank.phone.ret(cands[i].x, cands[i].y, "bglconvert") end
            return { untilFn = function() return App.owned(spec.id) < before end, timeout = 1500, poll = 50, after = 0,
                     finish = function() spec.ok = App.owned(spec.id) < before end }
        end
    end
    local function decide(cands, i, n)
        return function()
            if spec.ok then
                done = done + 1
                if done < 5 and App.owned(spec.id) >= 100 then return { insert = cycleSteps(n + 1), after = 0 } end
                return 0
            end
            if spec.kind == "phone" and i < #cands then return { insert = { attempt(cands, i + 1), decide(cands, i + 1, n) }, after = 0 } end
            App.alert("`4Auto CV failed: " .. (spec.kind == "phone" and "no Telephone accepted the conversion." or "the server did not convert."))
            return "stop"
        end
    end
    cycleSteps = function(n)
        local cands = spec.kind == "phone" and Bank.phone.findAll(Bank.phone.AUTO_RADIUS, 3) or nil
        if cands and #cands == 0 then
            return { function() App.alert("`4Auto CV failed: no Telephone within " .. Bank.phone.AUTO_RADIUS .. " tiles to convert DL."); return "stop" end }
        end
        return { attempt(cands, 1), decide(cands, 1, n) }
    end
    local steps = {
        function()
            if App.owned(spec.id) < 100 and App.owned(spec.id) + (picked or 0) >= 100 then
                return { untilFn = function() return App.owned(spec.id) >= 100 end, timeout = 1000, poll = 50, after = 0 }
            end
            return 0
        end,
        function() if App.owned(spec.id) >= 100 then return { insert = cycleSteps(1), after = 0 } end return "stop" end,
    }
    App.later(250, function()
        World.runSeq(steps, function()
            Bank.phone.autoUntil = Script.GetTime() + 1000
            if done > 0 then App.alert(("Auto CV: converted %d %s to %d %s"):format(done * 100, spec.from, done, spec.to)) end
        end)
    end)
end
App.state.bank = nil
function App.toggleCommand(key, label)
    return function()
        App.setToggle(key, not App.prefs[key])
        App.alert(label .. " is now " .. (App.prefs[key] and "`2ON" or "`4OFF"))
    end
end
function Bank.bankDeposit(a)
    a = Util.clip(tostring(a or "")):lower()
    local have = Bank.bglEquiv()
    local all = (a == "" or a == "all")
    local n = all and have or tonumber(a)
    if not n or n ~= math.floor(n) or n <= 0 then
        if all then App.alert("`4You have no Blue Gem Locks to deposit.") else App.print("`4Usage: /depo [all|amount]") end
        return
    end
    if n > have then App.alert("`4You only have " .. have .. " BGL to deposit."); return end
    local before, moved = Bank.bglEquiv(), 0
    World.runSeq({ function()
        Tracker.reply("dialog_name|bank_deposit\nbgl_count|" .. n)
        return { untilFn = function() return Bank.bglEquiv() < before end, timeout = 1500, poll = 50, after = 60,
                 finish = function() moved = before - Bank.bglEquiv() end }
    end }, function()
        if moved <= 0 then App.alert("`cThe bank did not respond."); return end
        if App.state.bank then App.state.bank = App.state.bank + moved end
        App.alert("Deposited " .. moved .. " BGL")
    end)
end
function Bank.bankWithdraw(a)
    a = Util.clip(tostring(a or "")):lower()
    local n
    if a == "" or a == "all" then
        if App.state.bank == nil then App.alert("`4Bank balance unknown. Open your bank once so it can sync, or use /with <amount>."); return end
        if App.state.bank <= 0 then App.alert("`4Your bank is empty."); return end
        n = App.state.bank
    else n = tonumber(a) end
    if not n or n ~= math.floor(n) or n <= 0 then App.print("`4Usage: /with [all|amount]"); return end
    local before, moved = Bank.bglEquiv(), 0
    World.runSeq({ function()
        Tracker.reply("dialog_name|bank_withdraw\nbgl_count|" .. n)
        return { untilFn = function() return Bank.bglEquiv() > before end, timeout = 1500, poll = 50, after = 60,
                 finish = function() moved = Bank.bglEquiv() - before end }
    end }, function()
        if moved <= 0 then App.alert("`cThe bank did not respond. Is that more than the bank holds?"); return end
        if App.state.bank then App.state.bank = math.max(0, App.state.bank - moved) end
        App.alert("Withdrew " .. moved .. " BGL")
    end)
end
function Bank.dropAllLocks()
    local steps, any, dropped = {}, false, 0
    local okInv, inv = pcall(GetInventory)
    for _, it in ipairs(okInv and inv or {}) do
        if (it.id == 242 or it.id == 1796 or it.id == 7188 or it.id == 11550) and (it.amount or 0) > 0 then
            any = true
            local id, n, before = it.id, it.amount, 0
            steps[#steps + 1] = function()
                before = App.owned(id)
                if before <= 0 then return 0 end
                Tracker.reply("dialog_name|drop\nitem_drop|" .. id .. "|\nitem_count|" .. math.min(n, before))
                return { untilFn = function() return App.owned(id) < before end, timeout = 1200, after = 40, poll = 50,
                         finish = function() dropped = dropped + math.max(0, before - App.owned(id)) * Arena.host.VAL[id] end }
            end
        end
    end
    if not any then App.alert("`4No locks in your backpack."); return end
    World.runSeq(steps, function() if dropped > 0 then Tracker.record("Dropped", "WL value (proxy drops)", dropped); App.alert("Dropped " .. Arena.host.fmtValue(dropped)) end end)
end
function Tracker.fastDialog(d)
    local low = d:lower()
    local kind = (App.prefs.FastDrop and low:find("drop", 1, true) and "drop")
        or (App.prefs.FastTrash and low:find("destroy", 1, true) and "trash")
    if not kind or not low:find("you have", 1, true) then return false end
    local id = d:match("add_label_with_icon|big|.-|left|(%d+)") or d:match("embed_data|itemID|(%d+)")
    local n = low:match("you have (%d+)")
    if not (id and n) then return false end
    if kind == "drop" then Tracker.reply("dialog_name|drop\nitem_drop|" .. id .. "|\nitem_count|" .. n .. "|\ncount|" .. n)
    else Tracker.reply("dialog_name|trash\nitem_trash|" .. id .. "|\nitem_count|" .. n .. "|\ncount|" .. n) end
    return true
end
Arena.showWindow = nil
function Arena.btkCmds(fn, name, desc)
    App.command("btk" .. name, "/btk" .. name, desc, fn)
    App.command("bj" .. name,  "/bj" .. name,  desc .. " (BJ alias)", fn)
end
Arena.btkCmds(function()
    if App.state.btk.auto.on or App.state.btk.busy then App.alert("`cStop the auto host first."); return end
    App.settings.set("BTKMode", App.prefs.BTKMode == 1 and 2 or 1)
    App.state.btk.m = nil
    App.alert("Enabled " .. (App.prefs.BTKMode == 2 and "BJ" or "BTK") .. " Mode")
end, "", "Switch game mode (BTK / BJ).")
Arena.btkCmds(Arena.host.take,  "bet",   "Take bets and calculate tax.")
Arena.btkCmds(Arena.host.check, "gems",  "Check gems and announce the winner.")
Arena.btkCmds(Arena.host.drop,  "drop",  "Drop prize and tax, reset the round.")
Arena.btkCmds(function() Arena.btkAddBreak(1) end, "posbreak1", "Add your tile to Break P1 (1 or 3 tiles).")
Arena.btkCmds(function() Arena.btkAddBreak(2) end, "posbreak2", "Add your tile to Break P2 (1 or 3 tiles).")
Arena.btkCmds(function() Arena.btkClearBreak(1) end, "clearbreak1", "Clear the Break P1 tiles.")
Arena.btkCmds(function() Arena.btkClearBreak(2) end, "clearbreak2", "Clear the Break P2 tiles.")
Arena.btkCmds(function() Arena.host.listClear("BTKBet1List", "Bet P1") end, "clearbet1", "Clear the Bet P1 tiles.")
Arena.btkCmds(function() Arena.host.listClear("BTKBet2List", "Bet P2") end, "clearbet2", "Clear the Bet P2 tiles.")
Arena.btkCmds(function() Arena.host.listClear("BTKTaxList", "Tax") end, "cleartax", "Clear the tax tiles.")
Arena.btkCmds(function()
    if App.prefs.BTKMode == 2 or (App.state.btk.m and App.state.btk.m.tie) then Arena.host.manualNext()
    elseif App.state.btk.ch.active then Arena.chandStop("stopped by you.")
    else Arena.chandStart() end
end, "chand", "BJ: place for next player. BTK: start/stop backpack chandeliers.")
Arena.btkCmds(function() Arena.host.bjGo() end, "go", "BJ: the asked player says GO (breaks again).")
Arena.btkCmds(function() Arena.host.bjStop() end, "stop", "BJ: the asked player says STOP (stands).")
Arena.btkCmds(function() Arena.host.stand() end, "stand", "BJ: alias for /bjstop (player stops).")
Arena.btkCmds(function() Arena.host.setupStart() end, "setup", "Guided setup: punch tiles (saved per world).")
Arena.btkCmds(function() Arena.host.setupNext() end, "next", "Next / skip step of guided setup.")
Arena.btkCmds(function() Arena.host.setupCancel() end, "cancel", "Cancel guided setup and keep old layout.")
Arena.btkCmds(function() Arena.host.exportWorld() end, "export", "Print this world's layout as a BK.PRESETS line.")
Arena.btkCmds(function() Arena.host.restore(nil); Arena.host.saveWorld(); App.alert("Layout of " .. tostring(App.state.btk.world) .. " cleared") end, "clearworld", "Forget this world's BTK layout.")
Arena.btkCmds(function() Arena.host.resetRound() end, "reset", "Forget the current round (nothing is dropped).")
for cmd, label in pairs({ center = "Host Center", posbet1 = "Bet P1", posbet2 = "Bet P2", postax = "Tax Tile" }) do
    Arena.btkCmds(function() Arena.btkSetHere(label) end, cmd, "Add/set '" .. label .. "' to YOUR current tile.")
end
for i = 1, 2 do
    Arena.btkCmds(function()
        local x, y = World.tilePosAny()
        if not x then App.alert("`cYou are not in a world."); return end
        App.settings.set("BTKSpot" .. i .. "X", x); App.settings.set("BTKSpot" .. i .. "Y", y)
        Arena.host.saveWorld()
        App.alert("Pull spot P" .. i .. " set to (" .. x .. ", " .. y .. ")")
    end, "spot" .. i, "Set P" .. i .. " pull spot to YOUR tile (Full Auto Host).")
end
Arena.btkCmds(function() if App.state.btk.auto.on then Arena.host.autoStop() else Arena.host.autoStart(false) end end, "auto", "Auto Host (no pulling): takes bets, places chands, drops prize.")
Arena.btkCmds(function() if App.state.btk.auto.on then Arena.host.autoStop() else Arena.host.autoStart(true) end end, "autofull", "Full Auto Host: pulls players who type join word, runs rounds automatically.")
Arena.btkCmds(function(a)
    local n = tonumber(a)
    if n == 1 or n == 3 then
        if App.state.btk.auto.on or App.state.btk.busy then App.alert("`cStop auto host before changing tile mode."); return end
        App.settings.set("BTKChandTiles", n)
        App.alert("Chandelier tiles set to " .. App.prefs.BTKChandTiles .. (App.prefs.BTKChandTiles == 1 and " (BTK places 3x on 1 tile)" or " (BTK places 1x on 3 tiles)"))
    else
        App.alert("`4Usage: /btktiles 1 or /btktiles 3 (only 1 or 3 allowed). Current: " .. App.prefs.BTKChandTiles)
    end
end, "tiles", "Set chandelier tile count: 1 (places 3x in BTK) or 3 (places 1x each).")
Arena.btkCmds(function(a) local n = tonumber(a); if n and n >= 0 and n <= 50 then App.settings.set("BTKTaxPct", math.floor(n)); App.alert("BTK tax set to " .. App.prefs.BTKTaxPct .. "%") else App.alert("`4Usage: /btktaxpct 0-50") end end, "taxpct", "Set tax percent taken from the pot (/btktaxpct 5).")
Arena.btkCmds(function(a) local n = tonumber(a); if n and n >= 0 and n <= 100 then App.settings.set("BTKTaxShare", math.floor(n)); App.alert("BTK tax drop share set to " .. App.prefs.BTKTaxShare .. "%") else App.alert("`4Usage: /btktaxshare 0-100") end end, "taxshare", "Set share of tax dropped on tax tiles (/btktaxshare 50).")
Arena.btkCmds(function(a) if Util.clip(a) ~= "" then App.settings.set("BTKJoinWord", Util.clip(a)) end App.print("Join word: `2" .. App.prefs.BTKJoinWord) end, "joinword", "Set the word players type to join Full Auto Host.")
Arena.btkCmds(function(a) if tonumber(a) then App.settings.set("BTKStopWait", a) end App.print("BJ stop/go wait: `2" .. App.prefs.BTKStopWait .. "s") end, "stopwait", "Set seconds to answer stop/go in BJ.")
Arena.btkCmds(function(a) if tonumber(a) then App.settings.set("BTKAutoTimeout", a) end App.print("Break timeout: `2" .. App.prefs.BTKAutoTimeout .. "s") end, "timeout", "Set break timeout in seconds (30-1800).")
Arena.btkCmds(function(a) if tonumber(a) then App.settings.set("BTKPhone", a) end App.print("Telephone number: `2" .. App.prefs.BTKPhone) end, "phone", "Set telephone number for DL to BGL conversion.")
Arena.btkCmds(function()
    if App.state.btk.auto.on and App.state.btk.auto.phase == "bets" then App.state.btk.seats = {}; App.alert("Seats cleared")
    else App.alert("`cSeats can only be cleared while Auto Host is waiting for bets.") end
end, "kick", "Free both seats while waiting for bets.")
App.command("btkhelp", "/btkhelp", "Show all BTK / BJ commands.", function()
    local lines = { "add_label_with_icon|big|`4BTK / BJ `wCommands|left|340|", "add_spacer|small|" }
    for _, c in ipairs(App.commandList) do
        if c.name:find("^btk") then
            lines[#lines + 1] = "add_smalltext|`b" .. c.usage:gsub("|", "/") .. " `w- " .. c.desc:gsub("|", "/") .. "|"
        end
    end
    lines[#lines + 1] = "end_dialog|btkhelp|Close||"
    Panel.dialogs.display(table.concat(lines, "\n"))
end)
App.command("buychand", "/buychand", "Go to SHOPY and buy 250 Chandeliers from (113,145).", function() Shopper.start() end)
App.command("cv", "/cv", "Convert every lock you have upward now (WL > DL > BGL > Black GL).", function() Arena.host.runCV(false) end)
App.command("xy", "/xy", "Toggle live on-screen tile (x, y) readout.", function()
    App.state.showXY = not App.state.showXY
    if not App.state.showXY then Panel.overlay("") end
    App.alert((App.state.showXY and "Showing" or "Hiding") .. " live XY")
end)
App.command("gempop", "/gempop", "Toggle chat/bubble gem pop on BTK break tiles.", function()
    App.settings.set("GemPop", not App.prefs.GemPop)
    Gems.last, Gems.announced, Gems.changedAt = {}, {}, {}
    App.alert((App.prefs.GemPop and "Enabled" or "Disabled") .. " Gem Pop")
end)
App.command("gemtile", "/gemtile", "Toggle on-tile gem count overlay (item ID 112).", function()
    App.settings.set("GemTileOverlay", not App.prefs.GemTileOverlay)
    App.alert((App.prefs.GemTileOverlay and "Enabled" or "Disabled") .. " On-Tile Gem Numbers")
end)
App.command("fastdisp", "/fastdisp", "Toggle click Display Box to take item (no teleport).", function()
    App.settings.set("FastDisp", not App.prefs.FastDisp)
    App.alert((App.prefs.FastDisp and "Enabled" or "Disabled") .. " Fast Display Box")
end)
App.command("autofish", "/autofish", "Toggle Auto Fish.", function()
    App.state.fish.enabled = not App.state.fish.enabled; App.state.fish.state = "idle"
    App.alert("Auto Fish " .. (App.state.fish.enabled and "`2started" or "`4stopped"))
end)
App.command("blue",  "/blue",  "Convert a Black Gem Lock into Blue Gem Locks.", function() Tracker.reply("dialog_name|info_box\nbuttonClicked|make_bluegl") end)
App.command("black", "/black", "Convert 100 Blue Gem Locks into a Black Gem Lock.", function() Tracker.reply("dialog_name|info_box\nbuttonClicked|make_bgl") end)
App.command("depo",  "/depo [all|amount]", "Deposit Blue Gem Locks into the bank (all = everything).", function(a) Bank.bankDeposit(a) end)
App.command("with",  "/with [all|amount]", "Withdraw Blue Gem Locks from the bank (all = everything).", function(a) Bank.bankWithdraw(a) end)
App.command("daw",   "/daw", "Drop all locks in your backpack.", Bank.dropAllLocks)
App.command("fastdrop",  "/fastdrop",  "Toggle fast drop (no confirmation).",  App.toggleCommand("FastDrop", "Fast drop"))
App.command("fasttrash", "/fasttrash", "Toggle fast trash (no confirmation).", App.toggleCommand("FastTrash", "Fast trash"))
Ui.box = {}
function Ui.box.apply()
    local name, pct = tostring(App.prefs.ChatBox or ""):match("^(.*)|(%d+)$")
    if not name then return false end
    local ok, res = pcall(Entities.Set, name, "alpha", tonumber(pct) / 100)
    return ok and res and true or false
end
App.command("chatbox", "/chatbox list [word] | set <name> <0-100> | off", "Fade or hide the blue chat box.", function(a)
    a = Util.clip(a)
    local name, pct = a:match("^set%s+(.-)%s+(%d+)$")
    if name then
        App.settings.set("ChatBox", name .. "|" .. math.min(100, tonumber(pct)))
        App.print(Ui.box.apply() and ("`2" .. name .. " set to " .. pct .. "%") or ("`4Could not change " .. name))
    elseif a == "off" then
        local old = tostring(App.prefs.ChatBox):match("^(.*)|%d+$")
        if old then pcall(Entities.Set, old, "alpha", 1) end
        App.settings.set("ChatBox", "")
        App.print("Chat box restored.")
    else
        local word = a:match("^list%s+(.+)$")
        local words = word and { word:lower() } or { "chat", "console", "log", "bubble", "back" }
        local ok, list = pcall(Entities.List)
        local n = 0
        for _, e in ipairs(ok and type(list) == "table" and list or {}) do
            for _, w in ipairs(words) do
                if tostring(e):lower():find(w, 1, true) then
                    n = n + 1
                    if n <= 40 then App.print("`9" .. tostring(e)) end
                    break
                end
            end
        end
        App.print(n .. " matches. Try: /chatbox set <name> 0")
    end
end)
Ui.box.LINES = {
    "`6SHIFT PROXY `wshowcase",
    "`2Casino: `wBJ and BTK auto host, Reme, Qeme, Leme",
    "`2Tools: `wfast drop, display take, pathfind, waypoints",
    "`2Farm: `wPTHT, auto surg, magplant scan",
    "`5Get it at `wdiscord.gg/shiftpr",
}
App.command("showcase", "/showcase [chat]", "Show off Shift Proxy; /showcase chat says it in chat.", function(a)
    if Util.clip(a):lower() == "chat" then
        for i, line in ipairs(Ui.box.LINES) do
            App.later((i - 1) * 1500, function() Social.speak(line, true) end)
        end
        return
    end
    local d = "set_default_color|`o\nadd_label_with_icon|big|`6SHIFT PROXY|left|242|\nadd_spacer|small|\n"
    for i = 2, #Ui.box.LINES do d = d .. "add_textbox|" .. Ui.box.LINES[i] .. "|left|\n" end
    d = d .. "add_spacer|small|\nadd_smalltext|Type /showcase chat to say it in chat, /shift for the menu.|left|\nadd_quick_exit|\nend_dialog|shift_showcase||Close|\n"
    pcall(Client.ShowDialog, d)
end)
App.command("shift",     "/shift",       "Open the Shift Proxy menu.", function() Panel.dialogs.page("main") end)
App.command("proxy",     "/proxy",       "Open the Shift Proxy menu.", function() Panel.dialogs.page("main") end)
App.command("menu",      "/menu",        "Open the Shift Proxy menu.", function() Panel.dialogs.page("main") end)
App.command("shifthelp", "/shifthelp",   "Show the command list in a menu.", function()
    local lines = { "add_label_with_icon|big|`4Shift Proxy `wCommands|left|32|", "add_spacer|small|" }
    for _, c in ipairs(App.commandList) do
        if not (c.name:find("^btk") or c.name:find("^bj")) then
            lines[#lines + 1] = "add_smalltext|`b" .. c.usage:gsub("|", "/") .. " `w- " .. c.desc:gsub("|", "/") .. "|"
        end
    end
    lines[#lines + 1] = "end_dialog|shifthelp|Close||"
    Panel.dialogs.display(table.concat(lines, "\n"))
end)
App.command("imgui",     "/imgui",       "Open or close the full panel window.", function() Arena.showWindow(not App.prefs.ShowWindow); App.alert((App.prefs.ShowWindow and "Enabled" or "Disabled") .. " Panel Window") end)
App.command("modfly",    "/modfly",      "Toggle Ghost Fly (Modfly equivalent).", App.toggleCommand("GhostFly", "Ghost Fly"))
App.command("antipickup","/antipickup",  "Toggle Anti-Pickup.", App.toggleCommand("AntiPickup", "Anti-Pickup"))
App.command("hidespammer","/hidespammer","Toggle the console message filter.", App.toggleCommand("MessageFilter", "Message filter"))
App.command("autopull", "/autopull [on|off]", "Open the Auto Pull menu (or switch Auto Pull on/off).", function(a)
    a = Util.clip(a):lower()
    if a == "on" or a == "off" then Social.auto.setCfg("AutoPull", a == "on"); App.alert((a == "on" and "Enabled" or "Disabled") .. " Auto Pull")
    else Panel.dialogs.page("autopull") end
end)
App.command("pullmin", "/pullmin <50dl|2bgl|1500wl|off>", "Only auto-pull players holding at least this much.", function(a)
    if Util.clip(a) == "" then App.print("Auto Pull minimum balance: " .. Social.auto.fmtMin() .. ". Use /pullmin 50dl, 2bgl, 1500wl or off."); return end
    local wl = Social.auto.parseAmount(a)
    if not wl then App.print("`4Use /pullmin 50dl, /pullmin 2bgl, /pullmin 1500wl or /pullmin off."); return end
    Social.auto.setCfg("PullMinWL", wl)
    App.alert(wl == 0 and "Auto Pull minimum balance: off" or ("Auto Pull minimum balance: " .. Arena.host.fmtValue(wl)))
end)
App.command("pullunknown", "/pullunknown", "Toggle: pull players whose balance cannot be read.", function()
    Social.auto.setCfg("PullUnknown", not App.prefs.PullUnknown); App.alert((App.prefs.PullUnknown and "Enabled" or "Disabled") .. " pulling players whose balance can't be read")
end)
App.command("apbladd", "/apbladd <name|uid>", "Never auto-pull this player.", function(a)
    local ok, m = Social.auto.edit("add", a); if ok then App.alert(m) else App.print("`4" .. m) end end)
App.command("apblremove", "/apblremove <name|uid>", "Auto-pull this player again.", function(a)
    local ok, m = Social.auto.edit("remove", a); if ok then App.alert(m) else App.print("`4" .. m) end end)
App.command("apbllist", "/apbllist", "Show the Auto Pull blacklist.", function() App.print(Social.auto.listText()) end)
App.command("apblacklist", "/apblacklist add|remove|list <name|uid>", "Manage the Auto Pull blacklist.", function(args)
    local action, rest = Util.clip(args):match("^(%a+)%s*(.*)$")
    if action == "list" then App.print(Social.auto.listText()); return end
    if action == "add" or action == "remove" then local ok, m = Social.auto.edit(action, rest); if ok then App.alert(m) else App.print("`4" .. m) end; return end
    App.print("`4Usage: /apblacklist add|remove|list <name|uid>") end)
App.command("smodal",    "/smodal",      "Wrench a player to see their balance (toggle).", function()
    App.state.smodal = not App.state.smodal; App.alert("Wrench balance viewer: " .. (App.state.smodal and "`2ON" or "`4OFF")) end)
App.command("modal",     "/modal",       "Show your lock and gem totals.", function() Panel.overlay(Tracker.balanceSummary()) end)
App.command("showbal",   "/showbal",     "Alias of /modal.", function() Panel.overlay(Tracker.balanceSummary()) end)
App.command("calc",      "/calc <expr>", "Calculate: + - * / % and parentheses.", function(args)
    local ok, res = Util.runCalc(args)
    App.print(ok and ("`0Calc: `2" .. res) or ("`4" .. res)) end)
App.command("item",      "/item <name|id>", "Look up an item in the database.", function(args)
    Tracker.searchItems(args); App.print(App.state.itemResults) end)
App.command("dw",  "/dw <qty>",  "Drop World Locks.",     function(a) Bank.dropLock(Bank.lockByKey("wl"), a) end)
App.command("dd",  "/dd <qty>",  "Drop Diamond Locks.",   function(a) Bank.dropLock(Bank.lockByKey("dl"), a) end)
App.command("db",  "/db <qty>",  "Drop Blue Gem Locks.",  function(a) Bank.dropLock(Bank.lockByKey("bgl"), a) end)
App.command("dbl", "/dbl <qty>", "Drop Black Gem Locks.", function(a) Bank.dropLock(Bank.lockByKey("blk"), a) end)
App.command("dmode","/dmode",    "Toggle Donate Mode (wrench a Donation Box to set it).", function()
    App.settings.set("DonateMode", not App.prefs.DonateMode)
    if not App.prefs.DonateMode then App.state.donateX, App.state.donateY = 0, 0 end
    App.alert("Donate Mode " .. (App.prefs.DonateMode and "`2ON" or "`4OFF")) end)
App.command("pw",  "/pw <qty>",  "Donate World Locks.",     function(a) Bank.donate(Bank.lockByKey("wl"), a) end)
App.command("pd",  "/pd <qty>",  "Donate Diamond Locks.",   function(a) Bank.donate(Bank.lockByKey("dl"), a) end)
App.command("pb",  "/pb <qty>",  "Donate Blue Gem Locks.",  function(a) Bank.donate(Bank.lockByKey("bgl"), a) end)
App.command("pbl", "/pbl <qty>", "Donate Black Gem Locks.", function(a) Bank.donate(Bank.lockByKey("blk"), a) end)
App.command("pall","/pall",      "Donate all locks.",       Bank.donateAll)
App.command("takeall","/takeall","Withdraw everything from the Donation Box.", Bank.takeAllDonations)
App.command("tw",  "/tw <qty>",  "Add World Locks to trade.",     function(a) Bank.tradeAdd(Bank.lockByKey("wl"), a) end)
App.command("td",  "/td <qty>",  "Add Diamond Locks to trade.",   function(a) Bank.tradeAdd(Bank.lockByKey("dl"), a) end)
App.command("tb",  "/tb <qty>",  "Add Blue Gem Locks to trade.",  function(a) Bank.tradeAdd(Bank.lockByKey("bgl"), a) end)
App.command("tbl", "/tbl <qty>", "Add Black Gem Locks to trade.", function(a) Bank.tradeAdd(Bank.lockByKey("blk"), a) end)
App.command("tall","/tall",      "Add all locks to trade.",       Bank.tradeAll)
App.command("tclear","/tclear",  "Clear locks from the trade window.", Bank.tradeClear)
App.command("wrp", "/wrp", "Wrench mode: Pull.",  function() App.settings.set("WrenchMode", App.prefs.WrenchMode == 1 and 0 or 1); App.alert((App.prefs.WrenchMode == 1 and "Enabled " or "Disabled ") .. "Pull Mode") end)
App.command("wrk", "/wrk", "Wrench mode: Kick.",  function() App.settings.set("WrenchMode", App.prefs.WrenchMode == 2 and 0 or 2); App.alert((App.prefs.WrenchMode == 2 and "Enabled " or "Disabled ") .. "Kick Mode") end)
App.command("wrb", "/wrb", "Wrench mode: Ban.",   function() App.settings.set("WrenchMode", App.prefs.WrenchMode == 3 and 0 or 3); App.alert((App.prefs.WrenchMode == 3 and "Enabled " or "Disabled ") .. "Ban Mode") end)
App.command("wrt", "/wrt", "Wrench mode: Trade.", function() App.settings.set("WrenchMode", App.prefs.WrenchMode == 4 and 0 or 4); App.alert((App.prefs.WrenchMode == 4 and "Enabled " or "Disabled ") .. "Trade Mode") end)
App.command("bodywrench", "/bodywrench", "Toggle Body Wrench (touch a player's body with the Wrench selected).", function()
    App.settings.set("BodyWrench", not App.prefs.BodyWrench); App.alert((App.prefs.BodyWrench and "Enabled " or "Disabled ") .. "Body Wrench") end)
App.command("bw", "/bw", "Short for /bodywrench.", function()
    App.settings.set("BodyWrench", not App.prefs.BodyWrench); App.alert((App.prefs.BodyWrench and "Enabled " or "Disabled ") .. "Body Wrench") end)
App.command("autocv", "/autocv", "Toggle Auto CV (convert 100 WL/DL/BGL right after collecting them).", function()
    App.settings.set("AutoCVLocks", not App.prefs.AutoCVLocks); App.alert((App.prefs.AutoCVLocks and "Enabled " or "Disabled ") .. "Auto CV") end)
for _, t in ipairs({ { "buydl", 1 }, { "buybgl", 2 }, { "cvdl", 3 }, { "buychamp", 4 }, { "buychampbg", 5 }, { "buychampbulk", 6 } }) do
    App.command(t[1], "/" .. t[1], "Telephone: " .. Panel.TELE_LABELS[t[2] + 1] .. " (toggle).", function()
        Bank.phone.set(App.prefs.TeleMode == t[2] and 0 or t[2]) end)
end
App.command("telemenu", "/telemenu", "Open the Telephone menu.", function() Panel.dialogs.page("telephone") end)
App.command("telefind", "/telefind", "Show the nearest Telephone within 3 tiles.", function()
    local x, y = Bank.phone.find()
    if x then App.alert(string.format("Telephone found at (%d, %d)", x, y)) else App.alert("`4No Telephone within 3 tiles.") end end)
World.camera = { orig = {}, MIN = 0.01, MAX = 10 }
function World.camera.cam() local ok, c = pcall(Client.GetCamera); if ok and type(c) == "table" then return tonumber(c.scaleX), tonumber(c.scaleY) end end
function World.camera.scaleOf(name)
    local ok, e = pcall(Entities.Get, name)
    if ok and type(e) == "table" and type(e.scale2d) == "table" then return tonumber(e.scale2d.x), tonumber(e.scale2d.y) end
end
function World.camera.fmt(v) return v and string.format("%.2f", v) or "?" end
function World.camera.restoreAll() for name, o in pairs(World.camera.orig) do pcall(Entities.Set, name, "scale2d", o[1], o[2]) end World.camera.orig = {} end
App.command("zoomprobe", "/zoomprobe [text]", "List GUI entity names (filtered by text) and show the camera scale. Experimental.", function(a)
    if type(Entities) ~= "table" then App.print("Entities API is not available here."); return end
    local ok, names = pcall(Entities.List)
    if not ok or type(names) ~= "table" then App.print("Entities.List failed."); return end
    local words = Util.clip(a) ~= "" and { Util.clip(a):lower() } or { "world", "game", "camera", "zoom", "view", "scene", "map", "stage", "layer", "root" }
    local hits = {}
    for _, nm in ipairs(names) do
        local low = tostring(nm):lower()
        for _, w in ipairs(words) do if low:find(w, 1, true) then hits[#hits + 1] = nm; break end end
    end
    local sx, sy = World.camera.cam()
    App.print(("%d entities, %d match. Camera scale now %s x %s."):format(#names, #hits, World.camera.fmt(sx), World.camera.fmt(sy)))
    for i = 1, math.min(#hits, 25) do App.print("  " .. tostring(hits[i])) end
    if #hits > 25 then App.print("  ... " .. (#hits - 25) .. " more: narrow it with /zoomprobe <text>") end
    Tracker.write("Commands", "zoomprobe listed " .. #names .. " entities")
end)
App.command("zoomentity", "/zoomentity <name>", "Choose the GUI entity /zoom scales. Experimental.", function(a)
    a = Util.clip(a)
    if a == "" then App.print("Zoom entity: " .. (App.prefs.ZoomEntity ~= "" and App.prefs.ZoomEntity or "(none, run /zoomprobe first)")); return end
    if type(Entities) ~= "table" or not World.camera.scaleOf(a) then App.print("No scalable entity named '" .. a .. "'. Use /zoomprobe to find names."); return end
    App.settings.set("ZoomEntity", a); App.print("Zoom entity set to " .. a .. ".")
end)
App.command("zoom", "/zoom <0.01-10 | reset>", "Scale the chosen entity and report whether the camera really changed. Experimental.", function(a)
    a = Util.clip(a):lower()
    local name = App.prefs.ZoomEntity
    if type(Entities) ~= "table" then App.print("Entities API is not available here."); return end
    if name == "" then App.print("Pick an entity first: /zoomprobe, then /zoomentity <name>."); return end
    local ox, oy = World.camera.scaleOf(name)
    if not ox then App.print("Entity '" .. name .. "' was not found (the screen may have changed)."); return end
    local sx, sy
    if a == "reset" then
        local o = World.camera.orig[name]
        if not o then App.print("Nothing to reset: " .. name .. " is unchanged."); return end
        sx, sy = o[1], o[2]; World.camera.orig[name] = nil
    else
        local s = tonumber(a)
        if not s or s ~= s or s < World.camera.MIN or s > World.camera.MAX then App.print(("Use a number from %s to %s, or 'reset'."):format(World.camera.MIN, World.camera.MAX)); return end
        World.camera.orig[name] = World.camera.orig[name] or { ox, oy }
        sx, sy = s, s
    end
    local cb = World.camera.cam()
    if not Entities.Set(name, "scale2d", sx, sy) then App.print("The game refused the change."); return end
    App.later(500, function()
        local ca = World.camera.cam()
        local ex = World.camera.scaleOf(name)
        App.print(("%s scale %s -> %s. Camera scale %s -> %s."):format(name, World.camera.fmt(ox), World.camera.fmt(ex), World.camera.fmt(cb), World.camera.fmt(ca)))
        if cb and ca and math.abs(ca - cb) < 1e-6 and a ~= "reset" then
            App.print("The camera scale did NOT change, so this entity does not control zoom. Try another from /zoomprobe.")
        end
    end)
end)
World.motion = { mult = 1, orig = nil, base = nil, target = nil, lastTick = 0, MAX = 10000 }
function World.motion.state()
    local ok, st = pcall(Client.GetLocalState)
    if ok and type(st) == "table" and tonumber(st.acceleration) then return st end
end
function World.motion.apply()
    local st = World.motion.state()
    if not st then return false end
    local cur = tonumber(st.acceleration)
    if World.motion.target and math.abs(cur - World.motion.target) < 1e-6 then cur = World.motion.base end
    if not World.motion.orig then World.motion.orig = cur end
    World.motion.base = cur
    World.motion.target = (World.motion.mult == 1) and cur or math.min(World.motion.MAX, cur * World.motion.mult)
    local ok, queued = pcall(Client.SetLocalState, { acceleration = World.motion.target })
    return ok and queued == true
end
function World.motion.tick()
    if World.motion.mult == 1 or Script.GetTime() - World.motion.lastTick < 1000 then return end
    World.motion.lastTick = Script.GetTime()
    local st = World.motion.state()
    if st and World.motion.target and math.abs(tonumber(st.acceleration) - World.motion.target) > 1e-6 then World.motion.apply() end
end
function World.motion.restore()
    if World.motion.orig then pcall(Client.SetLocalState, { acceleration = World.motion.orig }) end
    World.motion.mult, World.motion.target = 1, nil
end
App.command("speed", "/speed [1-10|off]", "Move faster (multiplies your acceleration). /speed alone toggles x2.", function(a)
    a = Util.clip(a):lower()
    local m
    if a == "" then m = (World.motion.mult > 1) and 1 or 2
    elseif a == "off" or a == "reset" then m = 1
    else m = tonumber(a) end
    if not m or m ~= m or m < 1 or m > 10 then App.print("`4Use /speed 1 to 10, or /speed off."); return end
    local before = World.motion.state()
    if not before then App.print("`4Cannot read your movement state (no avatar yet)."); return end
    World.motion.mult = m
    if not World.motion.apply() then App.print("`4The game did not accept the speed change."); World.motion.mult = 1; return end
    App.later(600, function()
        local st = World.motion.state()
        local was, now = tonumber(before.acceleration), st and tonumber(st.acceleration)
        if m == 1 then App.alert("Speed back to normal")
        elseif now and math.abs(now - World.motion.target) < 1e-6 then App.alert(("Speed x%s (acceleration %s -> %s)"):format(m, was, now))
        else World.motion.mult, World.motion.target = 1, nil; App.print("`4The game ignored the speed change (acceleration is still " .. tostring(now) .. "). Speed left at normal.") end
    end)
end)
App.command("posautopull", "/posautopull", "Set the first free Auto Pull slot to your tile.", function()
    local x, y = World.tilePosAny()
    if not x then App.alert("`4You are not in a world."); return end
    for i = 1, 5 do
        if App.prefs["Pull" .. i .. "X"] == 0 then
            App.settings.set("Pull" .. i .. "X", x); App.settings.set("Pull" .. i .. "Y", y)
            App.alert(string.format("Auto Pull slot %d set to (%d, %d)", i, x, y)); return
        end
    end
    App.alert("`4All 5 Auto Pull slots are in use.") end)
App.command("clearposautopull", "/clearposautopull", "Clear all Auto Pull slots.", function()
    for i = 1, 5 do App.settings.set("Pull" .. i .. "X", 0); App.settings.set("Pull" .. i .. "Y", 0) end
    App.alert("Auto Pull slots cleared.") end)
App.command("skin", "/skin <preset|r g b>", "Change skin color.", function(args)
    local name = Util.clip(args):lower()
    for _, p in ipairs(Social.SKIN_PRESETS) do
        if p[1]:lower() == name then Social.setSkin(p[2], p[3], p[4]); return end
    end
    local r, g, b = args:match("(%d+)%s+(%d+)%s+(%d+)")
    if r then Social.setSkin(math.min(255, tonumber(r)), math.min(255, tonumber(g)), math.min(255, tonumber(b)))
    else App.print("`4Usage: /skin black|white|red|... or /skin <r> <g> <b>") end end)
for key, mode in pairs({ reme = 1, qeme = 2, leme = 3, lemes = 4, ceme = 5, lewa = 6 }) do
    App.command(key, "/" .. key, "Toggle the " .. Arena.modes[mode + 1] .. " spin reader.", function(a)
        local n = key == "lewa" and tonumber(Util.clip(a or ""))
        if n then
            if n ~= 5 and n ~= 6 and n ~= 7 and n ~= 8 then App.print("`4Usage: /lewa 5|6|7|8"); return end
            App.settings.set("CasinoLewaMulti", n); App.settings.set("CasinoMode", mode)
            App.alert("Enabled Lewa x" .. n); return
        end
        App.settings.set("CasinoMode", App.prefs.CasinoMode == mode and 0 or mode)
        App.alert(App.prefs.CasinoMode == 0 and "Disabled Casino Mode" or ("Enabled " .. Arena.modes[App.prefs.CasinoMode + 1] .. " Mode")) end)
end
Tracker.LOGS_PAGES = { collected = "logs_col", drops = "logs_drop", recent = "logs_recent", world = "logs_world", worlds = "logs_worlds", system = "logs_sys" }
App.command("logs", "/logs [collected|drops|recent|world|worlds|system|clear|console]", "Open the Logs menu: drops and collection ledger, recent events, worlds and system logs.", function(a)
    a = Util.clip(a or ""):lower()
    local mode, arg = a:match("^(%S+)%s*(.*)$")
    mode = mode or ""
    if mode == "drop" or mode == "dropped" then mode = "drops" end
    if mode == "collect" then mode = "collected" end
    if mode == "sys" then mode = "system" end
    if mode == "clear" or mode == "reset" then Tracker.ledgerReset(); App.alert("Ledger cleared"); return end
    if mode == "console" then
        local m2, a2 = arg:match("^(%S+)%s*(.*)$")
        for _, line in ipairs(Tracker.ledgerLines(m2 or "", a2)) do App.print(line) end
        return
    end
    if mode == "" then Panel.dialogs.page("logs"); return end
    if Tracker.LOGS_PAGES[mode] then Panel.dialogs.page(Tracker.LOGS_PAGES[mode]); return end
    App.print("`4Usage: /logs [collected|drops|recent|world|worlds|system|clear|console]") end)
App.command("sspin", "/sspin", "Toggle the short spin display (compact line) instead of the long spin.", function()
    App.settings.set("CasinoLong", not App.prefs.CasinoLong)
    if App.prefs.CasinoMode == 0 then App.settings.set("CasinoMode", 7) end
    App.alert(App.prefs.CasinoLong and "Long spin ON" or "Short spin ON (/sspin to go back)") end)
App.command("lewam", "/lewam <5|6|7|8>", "Set the Lewa multiplier (x5 to x8). No argument cycles.", function(a)
    local n = tonumber(Util.clip(a or ""))
    if not n then n = App.prefs.CasinoLewaMulti >= 8 and 5 or App.prefs.CasinoLewaMulti + 1 end
    if n < 5 or n > 8 then App.print("`4Usage: /lewam 5|6|7|8"); return end
    App.settings.set("CasinoLewaMulti", n); App.alert("Lewa multiplier x" .. n) end)
App.command("cstats", "/cstats", "Show spin counters and the last 10 spin numbers.", function()
    App.print(Arena.casinoStats()); App.print(Arena.casinoLast()) end)
App.command("cclear", "/cclear", "Reset the spin counters and spin log.", function()
    App.state.casino = { total = 0, real = 0, fake = 0, last = {}, zero = 0, nine = 0 }
    Tracker.LOGS.Casino = {}; App.alert("Casino stats cleared") end)
App.command("cecho", "/cecho", "Toggle echoing every read spin to the console.", function()
    App.settings.set("CasinoEcho", not App.prefs.CasinoEcho); App.alert(App.prefs.CasinoEcho and "Casino echo ON" or "Casino echo OFF") end)
App.command("slogs", "/slogs", "Show the casino/spin log in the console.", function()
    for i, e in ipairs(Tracker.LOGS.Casino) do if i > 10 then break end App.print(e.msg) end end)
App.command("spam", "/spam", "Toggle Auto-Spam.", function() Social.setSpam(not App.prefs.SpamEnabled) end)
App.command("chatgap", "/chatgap [ms]", "Show or set the delay between announcements (400-4000 ms). It also slows itself down if the server says Spam detected.", function(a)
    local n = tonumber(Util.clip(a))
    if n then
        n = math.max(Ui.chat.minGap, math.min(Ui.chat.maxGap, math.floor(n)))
        Ui.chat.gap, Ui.chat.baseGap = n, n
    end
    App.print("Announcement delay: `2" .. Ui.chat.gap .. " ms`w  queued: `2" .. #Ui.chat.q .. "`w  spam warnings: `2" .. Ui.chat.spamHits)
end)
App.command("addspam", "/addspam <text>", "Add an Auto-Spam message.", function(a)
    a = Util.clip((a:gsub("|", " ")))
    if a == "" then App.print("`4Usage: /addspam <text>"); return end
    local l = Social.spamList(); l[#l + 1] = a; Social.setSpamList(l); App.alert("Spam message #" .. #l .. " added.") end)
App.command("removespam", "/removespam", "Remove the last Auto-Spam message.", function()
    local l = Social.spamList(); table.remove(l); Social.setSpamList(l); App.alert("Last spam message removed.") end)
App.command("spamtext", "/spamtext <#> <text>", "Edit an Auto-Spam message.", function(a)
    local n, t = a:match("^(%d+)%s+(.+)$")
    local l = Social.spamList(); n = tonumber(n)
    if not n or not l[n] then App.print("`4Usage: /spamtext <#> <text>"); return end
    l[n] = Util.clip((t:gsub("|", " "))); Social.setSpamList(l); App.alert("Spam message #" .. n .. " updated.") end)
App.command("sbui", "/sbui", "Open Auto SB.", function() Megaphone.open() end)
App.command("sbstart", "/sbstart", "Start Super Broadcast.", function() Megaphone.start() end)
App.command("sbcopy", "/sbcopy", "Toggle copying a wrenched sign into the SB message.", function() Megaphone.copy() end)
App.command("sbstop", "/sbstop", "Stop Super Broadcast.", function() Megaphone.stop(true) end)
App.command("sbreset", "/sbreset", "Reset the SB counter.", function() Megaphone.reset() end)
App.command("sdbstart", "/sdbstart [reset]", "Start Super Duper Broadcast.", function(a) Social.startSDB(Util.clip(a) == "reset") end)
App.command("sdbstop", "/sdbstop", "Stop Super Duper Broadcast.", Social.stopSDB)
App.command("sdbreset", "/sdbreset", "Reset the SDB counter.", Social.resetSDB)
App.command("antidc", "/antidc", "Toggle anti-disconnect (keeps you from idling out).", function()
    App.settings.set("AntiDC", not App.prefs.AntiDC); App.alert("Anti-DC: " .. (App.prefs.AntiDC and "`2ON" or "`4OFF")) end)
App.command("afk", "/afk", "Toggle AFK status.", function() World.setAfk(App.state.afkSince == 0) end)
App.command("shiftunload", "/shiftunload", "Stop all Shift Proxy features and remove its hooks.", function()
    App.state.unloaded = true end)
Panel.dialogs.cur, Panel.dialogs.query = nil, ""
Panel.dialogs.BANNER = "interface/large/ShiftProxyBanner.rttex"
Panel.dialogs.LOGO   = "interface/large/ShiftProxyLogo.rttex"
Panel.dialogs.assets = { banner = false, logo = false }
Panel.dialogs.pages = {}
Panel.dialogs.later = App.later
function Panel.dialogs.run(cmd, arg)
    local fn = App.commands[cmd]
    if not fn then App.print("`4Unknown command /" .. tostring(cmd) .. ". Type /shifthelp for the list."); return end
    local ok, e = pcall(fn, arg or "")
    if not ok then Tracker.write("Errors", "Menu /" .. cmd .. ": " .. tostring(e)); App.print("`4/" .. tostring(cmd) .. " failed, see the Logs page.") end
end
do
    local function safe(s) return (tostring(s == nil and "" or s):gsub("[|\r\n]", " ")) end
    local function txt(v) if type(v) == "function" then local ok, r = pcall(v); return ok and r or "?" end return v end
    local function onoff(v) return v and "`2ON" or "`4OFF" end
    local function getPlayers() local ok, l = pcall(Client.GetPlayers); return (ok and type(l) == "table") and #l or 0 end
    local function T(label, get, set) return { kind = "toggle", label = label, get = get, set = set } end
    local function Tc(label, cmd, get) return T(label, get, function() Panel.dialogs.run(cmd) end) end
    local function Tcfg(label, key) return T(label, function() return App.prefs[key] end, function(v) App.settings.set(key, v); App.print((v and "Enabled " or "Disabled ") .. label) end) end
    local function B(label, fn, icon, close) return { kind = "button", label = label, fn = fn, icon = icon, close = close } end
    local function Bc(label, cmd, icon, amt, close) return B(label, function(f) Panel.dialogs.run(cmd, amt and (f.amt or "") or "") end, icon, close) end
    local function P(label, id, icon) return { kind = "page", label = label, id = id, icon = icon } end
    local function X(text, small) return { kind = "text", text = text, small = small } end
    local function H(text) return { kind = "header", text = text } end
    local function I(id, label, get, apply, maxlen) return { kind = "input", id = id, label = label, get = get, apply = apply, maxlen = maxlen or 24 } end
    local function Ix(id, label, default, maxlen) return { kind = "input", id = id, label = label, get = function() return txt(default or "") end, maxlen = maxlen or 24 } end
    local function C(label, get, cycle, icon)
        return B(function() return "`w" .. label .. ": `c" .. tostring(get()) end, cycle, icon)
    end
    local function numI(id, label, get, set, lo, hi)
        return I(id, label, get, function(v)
            local n = tonumber(v)
            if n then set(math.max(lo, math.min(hi, math.floor(n)))) else App.print("`4" .. label .. ": enter a number.") end
        end, 9)
    end
    local function cfgNum(id, label, key) return numI(id, label, function() return App.prefs[key] end, function(n) App.settings.set(key, n) end, App.defaults[key][2] or 0, App.defaults[key][3] or 2147483647) end
    local function cfgText(id, label, key, maxlen) return I(id, label, function() return App.prefs[key] end, function(v) App.settings.set(key, v); App.print(label .. " saved.") end, maxlen or 60) end
    local function def(id, title, icon, parent, items) Panel.dialogs.pages[id] = { id = id, title = title, icon = icon, parent = parent, items = items } end
    local function worldLine()
        local ok, w = pcall(GetWorld)
        local name, size = "none", ""
        if ok and type(w) == "table" and w.name and w.name ~= "" then name, size = tostring(w.name), " `8(" .. (w.width or 0) .. "x" .. (w.height or 0) .. ")" end
        local x, y = World.tilePosAny()
        return "`9World`0: `c" .. safe(name) .. size .. "   `9Tile`0: `c" .. tostring(x or "-") .. "," .. tostring(y or "-") .. "   `9Players`0: `c" .. getPlayers()
    end
    local function activeList()
        local a = {}
        local function add(c, name) if c then a[#a + 1] = name end end
        add(World.ptht.job, "PTHT"); add(World.autos.pnb, "PNB"); add(App.prefs.AutoPull, "Auto Pull"); add(PF, "Tap Path"); add(Walker.job, "Pathfinding")
        add(World.motion.mult > 1, "Speed x" .. World.motion.mult); add(Gadgets.zoom, "Mod Zoom")
        add(App.state.afkSince ~= 0, "AFK"); add(App.prefs.AntiDC, "Anti-DC"); add(App.state.fish.enabled, "Auto Fish")
        add(App.state.btk and App.state.btk.auto.on, "Auto Host"); add(App.prefs.SpamEnabled, "Auto Spam")
        add(App.state.sdb.running, "SDB"); add(Gadgets.surg.on, "Surgery"); add(App.state.mag.running, "Mag Scan")
        add(App.prefs.WrenchMode ~= 0, "Wrench " .. (Social.WRENCH_LABELS[App.prefs.WrenchMode + 1] or ""))
        add(App.prefs.CasinoMode ~= 0, "Casino " .. (Arena.modes[App.prefs.CasinoMode + 1] or ""))
        add(App.prefs.TeleMode ~= 0, "Telephone"); add(App.prefs.BodyWrench, "Body Wrench"); add(App.prefs.DonateMode, "Donate Mode")
        add(App.prefs.FastDrop, "Fast Drop"); add(App.prefs.FastTrash, "Fast Trash"); add(App.prefs.GhostFly, "Ghost Fly")
        add(App.prefs.MessageFilter, "Spam Filter"); add(App.state.smodal, "Balance Viewer"); add(App.state.showXY, "XY")
        return a
    end
    Panel.dialogs.activeList = activeList
    local function quick(label, get, toggle, icon)
        return B(function() return "`w" .. label .. ": " .. onoff(get()) end, toggle, icon)
    end
    local function nav(label, id, icon) return P(label, id, icon) end
    def("main", "Proxy Menu", 5770, nil, function()
        local act = activeList()
        local list = #act > 0 and table.concat(act, ", ") or "nothing"
        if #list > 150 then list = list:sub(1, 147) .. "..." end
        return {
            X(worldLine),
            X(function() return "`9Uptime`0: `c" .. Util.span(Script.GetTime() - App.state.startedAt) .. "   `9Access`0: `2" .. safe(App.state.authStatus) end),
            X(function() return "`9Wallet`0: `w" .. safe(Tracker.balanceSummary()) end),
            X("`9Active (" .. #act .. ")`0: `2" .. safe(list), true),
            P("PTHT & PNB", "ptht", 5640),
            quick("Bahasa Indonesia", function() return App.prefs.Indo end, function() Panel.dialogs.run("indo") end, 6128),
            H("QUICK TOGGLES"),
            quick("Tap Path", function() return PF end, function() Panel.dialogs.run("pf") end, 18),
            quick("Speed x2", function() return World.motion.mult > 1 end, function() Panel.dialogs.run("speed") end, 7068),
            quick("Auto Pull", function() return App.prefs.AutoPull end, function() App.settings.set("AutoPull", not App.prefs.AutoPull) end, 32),
            quick("AFK", function() return App.state.afkSince ~= 0 end, function() World.setAfk(App.state.afkSince == 0) end, 1436),
            quick("Anti-DC", function() return App.prefs.AntiDC end, function() App.settings.set("AntiDC", not App.prefs.AntiDC) end, 5770),
            quick("Fast Display", function() return App.prefs.FastDisp end, function() App.settings.set("FastDisp", not App.prefs.FastDisp) end, 242),
            quick("Auto Fish", function() return App.state.fish.enabled end, function() Panel.dialogs.run("autofish") end, 2480),
            H("MODULES"),
            nav("General", "general", 4758), nav("Movement", "move", 18), nav("Wrench", "wrench", 32),
            nav("Telephone", "telephone", 3898), nav("Auto Pull", "autopull", 1452), nav("Casino", "casino", 758),
            nav("Spam & SB", "spam", 2480), nav("AFK & Anti-DC", "afk", 1436), nav("BTK / BJ Host", "btk", 340),
            nav("Locks & Bank", "locks", 7188), nav("Donate & Trade", "donate", 1796), nav("Automation", "auto", 7068),
            nav("Calc & Items", "tools", 112), nav("Chat & Skin", "chat", 11550),
            nav("Shift Extras", "extras", 11550), nav("Logs", "logs", 6128), nav("Commands", "commands", 6128), nav("Settings", "settings", 5770), nav("About", "about", 242),
            H("SHORTCUTS"),
            B("Stop everything", function() Gadgets.stopAll() end, 112),
            Bc("Show my balance", "modal", 242),
            Bc("Open ImGui panel", "imgui", 1164),
        }
    end)
    def("general", "General", 4758, "main", function()
        local l = {
            H("MOVEMENT & VIEW"),
            Tc("Faster movement (x2)", "speed", function() return World.motion.mult > 1 end),
            Tc("Mod Zoom (re-enter world)", "modzoom", function() return Gadgets.zoom end),
            Tc("Live XY readout", "xy", function() return App.state.showXY end),
        }
        for _, t in ipairs(App.GENERAL) do
            local tt = t
            l[#l + 1] = T(tt.label, function() return App.prefs[tt.key] end, function(v) App.setToggle(tt.key, v) end)
        end
        local more = {
            H("DISPLAY BOXES & GEMS"),
            Tcfg("Click a tile to take its locks (and Display Box items)", "FastDisp"),
            T("Hop next to far Display Boxes", function() return Shelf.hop end, function(v) Shelf.hop = v end),
            Tc("Announce gems when you punch a tile", "gemcount", function() return Gadgets.gemCount end),
            Tcfg("Gem numbers on tiles", "GemTileOverlay"),
            H("DROPS"),
            Tcfg("Fast drop (no confirmation)", "FastDrop"),
            Tcfg("Fast trash (no confirmation)", "FastTrash"),
            H("WALLET"),
            Tc("Wrench a player to see their balance", "smodal", function() return App.state.smodal end),
            Bc("Show my balance", "modal", 242),
        }
        for _, it in ipairs(more) do l[#l + 1] = it end
        return l
    end)
    def("move", "Movement", 18, "main", function()
        local l = {
            H("FLYPATH"),
            X(function() return "`9State`0: `c" .. safe(Walker.statusText()) end),
            T("Tap a far tile to travel there", function() return PF end, function(v) if v ~= PF then Panel.dialogs.run("pf") end end),
            T("Require a double tap", function() return Walker.doubleTap end, function(v) Walker.doubleTap = v end),
            numI("fly", "Fly speed (px/s, 80-1200)", function() return Walker.flySpeed end, function(n) Walker.flySpeed = n end, 80, 1200),
            B("Stop moving", function() Walker.stop(false) end, 18),
            H("GO TO"),
            Ix("gx", "`wX", "", 4), Ix("gy", "`wY", "", 4),
            B("Fly to X, Y", function(f)
                local x, y = tonumber(f.gx), tonumber(f.gy)
                if x and y then Walker.go(x, y, true) else App.print("`4Enter X and Y first.") end
            end, 18),
            Ix("gp", "`wPlayer name", "", 20),
            B("Fly to player", function(f) Walker.goNamed(f.gp or "") end, 18),
            H("WAYPOINTS (this world)"),
            Ix("wn", "`wName for a new waypoint", "", 16),
            B("Save my tile as waypoint", function(f) local _, m = Walker.wpSet(f.wn or ""); App.print(m) end, 242),
        }
        local list = Walker.wpList()
        if #list == 0 then l[#l + 1] = X("`8No waypoints saved in this world yet.", true) end
        for _, w in ipairs(list) do
            local ww = w
            l[#l + 1] = B("`wGo: `c" .. ww.name .. " `8(" .. ww.x .. "," .. ww.y .. ")", function() Walker.go(ww.x, ww.y, true) end)
        end
        if #list > 0 then
            l[#l + 1] = Ix("wd", "`wWaypoint to delete", "", 16)
            l[#l + 1] = B("Delete waypoint", function(f) App.print(Walker.wpDel(f.wd or "") and "Waypoint removed." or "No such waypoint.") end)
        end
        l[#l + 1] = H("SPEED")
        for _, m in ipairs({ 1, 2, 3, 5, 8 }) do
            local mm = m
            l[#l + 1] = Bc(mm == 1 and "Normal speed" or ("Speed x" .. mm), "speed", nil, false)
            l[#l].fn = function() Panel.dialogs.run("speed", mm == 1 and "off" or tostring(mm)) end
        end
        return l
    end)
    def("wrench", "Wrench", 32, "main", function() return {
        H("WRENCH MODE (pick one)"),
        Tc("Wrench = Pull", "wrp", function() return App.prefs.WrenchMode == 1 end),
        Tc("Wrench = Kick", "wrk", function() return App.prefs.WrenchMode == 2 end),
        Tc("Wrench = World Ban", "wrb", function() return App.prefs.WrenchMode == 3 end),
        Tc("Wrench = Trade", "wrt", function() return App.prefs.WrenchMode == 4 end),
        X(function() return "`9Trade target`0: `c" .. safe(App.state.tradeTarget) end),
        H("OPTIONS"),
        Tc("Body Wrench (touch a player)", "bodywrench", function() return App.prefs.BodyWrench end),
        Tc("Balance viewer", "smodal", function() return App.state.smodal end),
        H("CHAT LINES (use {GrowID} for the name)"),
        cfgText("wpt", "`wPull line", "WrenchPullText"),
        cfgText("wkt", "`wKick line", "WrenchKickText"),
        cfgText("wbt", "`wBan line", "WrenchBanText"),
    } end)
    def("telephone", "Telephone", 3898, "main", function() return {
        X(function() return "`9Mode`0: `c" .. (Panel.TELE_LABELS[App.prefs.TeleMode + 1] or "Off") end),
        H("AUTO BUY (pick one)"),
        Tc("Buy Diamond Lock", "buydl", function() return App.prefs.TeleMode == 1 end),
        Tc("Buy Blue Gem Lock", "buybgl", function() return App.prefs.TeleMode == 2 end),
        Tc("Convert DL to BGL", "cvdl", function() return App.prefs.TeleMode == 3 end),
        Tc("Buy Champagne", "buychamp", function() return App.prefs.TeleMode == 4 end),
        Tc("Buy Champagne (Black Gems)", "buychampbg", function() return App.prefs.TeleMode == 5 end),
        Tc("Buy Champagne (Bulk)", "buychampbulk", function() return App.prefs.TeleMode == 6 end),
        H("CONVERSION"),
        Tc("Auto CV all locks", "autocv", function() return App.prefs.AutoCVLocks end),
        Bc("Convert locks now", "cv", 7188),
        Bc("Find nearby Telephone", "telefind", 3898),
    } end)
    def("autopull", "Auto Pull", 1452, "main", function()
        local l = {
            X(function() return "`9Minimum balance`0: `c" .. Social.auto.fmtMin() .. "   `9Blacklisted`0: `c" .. Social.auto.count() end),
            Tcfg("Auto Pull", "AutoPull"),
            Tcfg("Pull if the balance can't be read", "PullUnknown"),
            H("PULL TILES"),
        }
        for i = 1, 5 do
            local x, y = App.prefs["Pull" .. i .. "X"], App.prefs["Pull" .. i .. "Y"]
            l[#l + 1] = X("`wSlot " .. i .. "`0: " .. (x > 0 and ("`c(" .. x .. ", " .. y .. ")") or "`8free"), true)
        end
        local more = {
            Bc("Pull tile = where I stand", "posautopull", 1452),
            Bc("Clear all pull tiles", "clearposautopull", 1452),
            H("FILTERS"),
            Ix("amt", "`wValue or name", "", 24),
            Bc("Set minimum balance (50dl, 2bgl, off)", "pullmin", 1796, true),
            Bc("Blacklist: add a name or user ID", "apbladd", 32, true),
            Bc("Blacklist: remove a name or user ID", "apblremove", 32, true),
            Bc("Show the blacklist", "apbllist", 32),
        }
        for _, it in ipairs(more) do l[#l + 1] = it end
        return l
    end)
    def("casino", "Casino", 758, "main", function()
        local l = {
            X(function() return "`9Reader`0: `c" .. (Arena.modes[App.prefs.CasinoMode + 1] or "Off") .. "   `9Display`0: `c" .. (App.prefs.CasinoLong and "Long spin" or "Short spin") end),
            X(function() return Arena.casinoStats() end, true),
            X(function() return Arena.casinoLast() end, true),
            H("DISPLAY"),
            T("Long spin (Reme, Leme, Qeme, Lewa, Ceme)", function() return App.prefs.CasinoLong end, function(v) App.settings.set("CasinoLong", v) end),
            C("Short spin layout", function() return App.prefs.CasinoFormat == 1 and "value then spin" or "spin then value" end, function() App.settings.set("CasinoFormat", App.prefs.CasinoFormat % 2 + 1) end),
            Tcfg("Echo spins to console", "CasinoEcho"),
            H("LEWA MULTIPLIER"),
            C("Lewa multiplier", function() return "x" .. App.prefs.CasinoLewaMulti end, function() Panel.dialogs.run("lewam") end),
            B("`wLewa x5", function() Panel.dialogs.run("lewam", "5") end),
            B("`wLewa x6", function() Panel.dialogs.run("lewam", "6") end),
            B("`wLewa x7", function() Panel.dialogs.run("lewam", "7") end),
            B("`wLewa x8", function() Panel.dialogs.run("lewam", "8") end),
            H("SPIN READER"),
            T("All readers at once (default)", function() return App.prefs.CasinoMode == 7 end, function(v) App.settings.set("CasinoMode", v and 7 or 0) end),
            Tc("Only Reme", "reme", function() return App.prefs.CasinoMode == 1 end),
            Tc("Only Qeme", "qeme", function() return App.prefs.CasinoMode == 2 end),
            Tc("Only Leme", "leme", function() return App.prefs.CasinoMode == 3 end),
            Tc("Only Leme S", "lemes", function() return App.prefs.CasinoMode == 4 end),
            Tc("Only Ceme", "ceme", function() return App.prefs.CasinoMode == 5 end),
            Tc("Only Lewa", "lewa", function() return App.prefs.CasinoMode == 6 end),
            B("`wClear stats", function() Panel.dialogs.run("cclear") end),
            H("LATEST SPINS"),
        }
        for i = 1, 6 do
            local e = Tracker.LOGS.Casino[i]
            if e then l[#l + 1] = X("`8" .. e.at .. " `w" .. safe(e.msg):sub(1, 70), true) end
        end
        if not Tracker.LOGS.Casino[1] then l[#l + 1] = X("`8No spins recorded yet.", true) end
        return l
    end)
    def("spam", "Spam & Broadcast", 2480, "main", function()
        local l = {
            H("AUTO-SPAM"),
            T("Auto-Spam", function() return App.prefs.SpamEnabled end, function(v) Social.setSpam(v) end),
            cfgNum("sin", "Interval (ms, 2000-600000)", "SpamInterval"),
        }
        local msgs = Social.spamList()
        for i, m in ipairs(msgs) do l[#l + 1] = X("`w" .. i .. "`0: `c" .. safe(m), true) end
        if #msgs == 0 then l[#l + 1] = X("`8No spam messages yet.", true) end
        local more = {
            Ix("amt", "`wNew message", "", 100),
            Bc("Add message", "addspam", 2480, true),
            Bc("Remove last message", "removespam", 2480),
            H("SUPER BROADCAST"),
            Ix("sbm", "`wSB message", "", 90),
            Ix("sba", "`wAmount of SBs", "20", 4),
            B("Start SB with the message above", function(f) Megaphone.begin(f.sbm or "", f.sba or "20") end, 2480),
            Bc("Open Auto SB panel", "sbui", 2480),
            Bc("Start (uses the panel's message)", "sbstart", 2480), Bc("Stop", "sbstop", 2480), Bc("Reset counter", "sbreset", 2480),
            Bc("Copy a wrenched sign into the message", "sbcopy", 2480),
            H("SUPER DUPER BROADCAST"),
            X(function() return "`9SDB`0: " .. (App.state.sdb.running and "`2running" or "`4stopped") .. "   `9Sent`0: `c" .. App.state.sdb.count .. "/" .. App.prefs.SDBMax end, true),
            Bc("Start", "sdbstart", 2480), Bc("Start (reset count)", "sdbstart", 2480), Bc("Stop", "sdbstop", 2480), Bc("Reset counter", "sdbreset", 2480),
        }
        for _, it in ipairs(more) do l[#l + 1] = it end
        for _, it in ipairs(l) do if it.label == "Start (reset count)" then it.fn = function() Panel.dialogs.run("sdbstart", "reset") end end end
        return l
    end)
    def("afk", "AFK & Anti-DC", 1436, "main", function() return {
        H("AFK"),
        T("AFK mode", function() return App.state.afkSince ~= 0 end, function(v) World.setAfk(v) end),
        cfgText("am", "`wAFK message", "AfkMessage", 100),
        cfgText("ab", "`wBack message", "AfkBackMessage", 100),
        H("ANTI-DISCONNECT"),
        Tcfg("Anti-DC always on", "AntiDC"),
        Tcfg("Anti-DC while AFK", "AfkAntiDC"),
        C("Method", function() return App.prefs.AntiDCMode == 2 and "walk a step" or "movement packet" end, function() App.settings.set("AntiDCMode", App.prefs.AntiDCMode % 2 + 1) end),
        cfgNum("adi", "Interval (seconds, 10-120)", "AntiDCInterval"),
    } end)
    def("btk", "BTK / BJ Host", 340, "main", function() return {
        X(function() return "`9" .. safe(Arena.host.bjStatusText()) .. "   `9Auto`0: " .. (App.state.btk.auto.on and ("`2" .. safe(App.state.btk.auto.phase)) or "`4OFF") end),
        H("HOSTING"),
        T("AUTO HOST (no pulling)", function() return App.state.btk.auto.on and not App.state.btk.auto.pull end, function() Panel.dialogs.run("btkauto") end),
        T("FULL AUTO HOST (pulls players)", function() return App.state.btk.auto.on and App.state.btk.auto.pull end, function() Panel.dialogs.run("btkautofull") end),
        Tcfg("Gem numbers on tiles", "GemTileOverlay"),
        Tcfg("Gem pop (chat/bubble)", "GemPop"),
        Bc("Switch BTK / BJ", "btk", 340), Bc("Take bets", "btkbet", 242),
        Bc("Chandeliers / Next", "btkchand", 340), Bc("BJ: GO (break)", "bjgo", 340), Bc("BJ: STOP (stand)", "bjstop", 340),
        Bc("Check gems", "btkgems", 112), Bc("Drop prize & reset", "btkdrop", 11550), Bc("Reset round", "btkreset", 32),
        Bc("Buy 250 Chands (SHOPY)", "buychand", 340),
        H("SETUP"),
        Bc("GUIDED SETUP (punch tiles)", "btksetup", 340), Bc("Setup: next / skip", "btknext", 340), Bc("Setup: cancel", "btkcancel", 340),
        Bc("Set host center", "btkcenter", 340), Bc("Set P1 pull spot", "btkspot1", 32), Bc("Set P2 pull spot", "btkspot2", 32),
        Bc("Add bet tile P1", "btkposbet1", 242), Bc("Add bet tile P2", "btkposbet2", 242),
        Bc("Add break tile P1", "btkposbreak1", 340), Bc("Add break tile P2", "btkposbreak2", 340),
        Bc("Add tax tile", "btkpostax", 1452),
        H("RULES"),
        cfgNum("tax", "Tax percent (0-50)", "BTKTaxPct"),
        cfgNum("tsh", "Tax drop share (0-100)", "BTKTaxShare"),
        cfgText("jw", "`wJoin word", "BTKJoinWord", 20),
        Bc("BTK command list", "btkhelp", 6128, false, true),
    } end)
    def("locks", "Locks & Bank", 7188, "main", function() return {
        X(function() return "`w" .. safe(Tracker.balanceSummary()) end),
        Tc("Auto CV all locks", "autocv", function() return App.prefs.AutoCVLocks end),
        Ix("amt", "`wAmount", "", 9),
        H("DROP"),
        Bc("Drop World Locks", "dw", 242, true), Bc("Drop Diamond Locks", "dd", 1796, true),
        Bc("Drop Blue Gem Locks", "db", 7188, true), Bc("Drop Black Gem Locks", "dbl", 11550, true),
        Bc("Drop ALL locks", "daw", 7188),
        H("BANK"),
        Bc("Deposit BGL (amount or all)", "depo", 7188, true), Bc("Withdraw BGL (amount or all)", "with", 7188, true),
        H("CONVERT"),
        Bc("Convert locks now", "cv", 7188),
        Bc("Black GL -> Blue GL", "blue", 7188), Bc("Blue GL -> Black GL", "black", 11550),
    } end)
    def("extras", "Shift Extras", 11550, "main", function()
        local g, x, m = World.lingo, World.extra, World.more
        local function call(name, value) World.act[name](value or "") end
        local function flip(label, get, name) return T(label, get, function() call(name) end) end
        local function act(label, fn) return B(label, fn) end
        return {
            H("AUTO TRANSLATE"),
            T("Translate what I type", function() return g.send end, function(v) g.send = v end),
            T("Translate what others say", function() return g.read end, function(v) g.read = v end),
            P("Customize", "custom", 5770),
            I("aikey", "`wGemini API key (for AI)", function() return g.key == "" and "" or "saved" end, function(v) if v ~= "saved" then g.key = v end end, 100),
            X(function() return "`9Engine`0: " .. (g.key == "" and "`wGoogle Translate" or "`2Gemini AI") end),
            H("PLAYERS"),
            act("Pull last player again", function() call("repull") end),
            act("Pull everyone", function() call("pullall") end),
            act("Stop pulling", function() call("pullall", "stop") end),
            H("AUTOMATION"),
            flip("Auto collect drops", function() return x.collect end, "collect"),
            flip("Rainbow skin", function() return x.rainbow end, "rbskin"),
            flip("Auto rejoin world", function() return m.rejoin end, "rejoin"),
            Ix("seed", "`wSeed ID", "", 6), Ix("tiles", "`wTiles to plant", "10", 3),
            act("Plant my row", function(f) call("sow", (f.seed or "") .. " " .. (f.tiles or "")) end),
            Ix("item", "`wBuff item ID", "", 6), Ix("mins", "`wEvery (minutes)", "30", 3),
            act("Start auto buff", function(f) call("buff", (f.item or "") .. " " .. (f.mins or "")) end),
            act("Stop auto buff", function() call("buff", "off") end),
            H("TOOLS"),
            act("Respawn", function() call("res") end),
            act("Rejoin this world", function() call("relog") end),
            act("Count floor drops", function() call("drops") end),
            Ix("tagname", "`wCustom name", "", 40),
            act("Use custom name", function(f) call("tag", f.tagname) end),
            act("Restore my name", function() call("tag", "off") end),
            Ix("fpsval", "`wFPS limit", "60", 4),
            act("Set FPS", function(f) call("fps", f.fpsval) end),
            Ix("amount", "`wTax amount", "", 12), Ix("rate", "`wTax percent", "5", 5),
            act("Work out tax", function(f) call("tax", (f.amount or "") .. " " .. (f.rate or "")) end),
        }
    end)
    def("custom", "Customize Extras", 5770, "extras", function()
        local function lang(id, label, key)
            return I(id, label, function() return App.prefs[key] end, function(v) if v:match("^%a%a$") then App.settings.set(key, v:lower()) end end, 2)
        end
        return {
            H("TRANSLATE"),
            lang("mine", "`wMy language", "LingoMine"), lang("theirs", "`wTheir language", "LingoTheirs"),
            cfgText("style", "`wAI writing style", "LingoStyle", 60),
            cfgText("model", "`wAI model", "LingoModel", 40),
            cfgText("color", "`wName color code", "LingoColor", 1),
            Tcfg("Show the original text too", "LingoOriginal"),
            H("SPEED AND RANGE"),
            cfgNum("range", "`wCollect range (tiles)", "CollectRange"),
            cfgNum("cgap", "`wCollect delay (ms)", "CollectDelay"),
            cfgNum("rgap", "`wRainbow delay (ms)", "RainbowDelay"),
            cfgNum("pgap", "`wPull delay (ms)", "PullDelay"),
            cfgNum("sgap", "`wPlant delay (ms)", "SowDelay"),
        }
    end)
    def("autos", "Auto Tools", 7068, "extras", function()
        local a = World.autos
        return {
            H("GEIGER"),
            T("Auto geiger", function() return World.farm.hunt ~= nil end, function(v) if v then World.farm.startHunt(false) else World.farm.hunt = nil end end),
            B("Start and buy a counter if none", function() World.farm.startHunt(true) end),
            H("FARMING"),
            Ix("fseed", "`wSeed ID", "", 6), Ix("fcount", "`wTiles to plant", "20", 3),
            B("Loop: plant, wait, harvest", function(f) World.farm.startLoop(f.fseed, f.fcount) end),
            B("Harvest all trees", function() World.farm.harvest(World.farm.trees()) end),
            B("Harvest my row", function() local _, y = World.tilePos(); World.farm.harvest(World.farm.trees(y)) end),
            B("Stop farming", function() World.farm.loop, World.farm.reap, World.more.sow = nil, nil, nil end),
            H("STORAGE"),
            Ix("ditem", "`wItem ID to drop", "", 6), Ix("dkeep", "`wAmount to keep", "0", 3),
            B("Start auto drop", function(f) World.farm.startDrop(f.ditem, f.dkeep) end),
            B("Stop auto drop", function() World.farm.drop = nil end),
            H("GENERAL"),
            T("Auto collect drops", function() return World.extra.collect end, function(v) World.extra.collect = v end),
            T("Auto rejoin world", function() return World.more.rejoin end, function(v) if v ~= World.more.rejoin then World.act.rejoin() end end),
            H("PUNCH AND BUILD"),
            X("Stand, face the empty spot, then start.", true),
            Ix("block", "`wBlock ID", a.pnbId, 6),
            B("Start punch and build", function(f) a.pnbId = f.block or ""; a.startPnb(f.block) end),
            B("Stop punch and build", function() a.pnb = nil end),
            cfgNum("pnbms", "`wDelay (ms)", "PnbDelay"),
            H("LOCKS"),
            T("Auto combine 100 locks upward", function() return a.lock end, function(v) a.lock = v end),
            H("AUTO TRASH (cannot be undone)"),
            Ix("tids", "`wItem IDs, comma separated", "", 60),
            Ix("keep", "`wAmount to keep", "0", 3),
            B("Start auto trash", function(f) a.startTrash(f.tids, f.keep) end),
            B("Stop auto trash", function() a.trash = nil end),
            H("AUTO BUY (spends your gems)"),
            Ix("code", "`wStore item code", "", 30),
            Ix("times", "`wHow many times", "1", 3),
            B("Start buying", function(f) a.startBuy(f.code, f.times) end),
            B("Stop buying", function() a.buy = nil end),
        }
    end)
    def("donate", "Donate & Trade", 1796, "main", function() return {
        H("DONATION BOX"),
        Tc("Donate mode (wrench a box to set it)", "dmode", function() return App.prefs.DonateMode end),
        X(function() return "`9Box`0: " .. ((App.state.donateX or 0) > 0 and ("`c(" .. App.state.donateX .. ", " .. App.state.donateY .. ")") or "`8not set") end, true),
        Ix("amt", "`wAmount", "", 9),
        Bc("Donate World Locks", "pw", 242, true), Bc("Donate Diamond Locks", "pd", 1796, true),
        Bc("Donate Blue Gem Locks", "pb", 7188, true), Bc("Donate Black Gem Locks", "pbl", 11550, true),
        Bc("Donate ALL locks", "pall", 7188), Bc("Take everything out", "takeall", 7188),
        H("TRADE WINDOW"),
        X(function() return "`9Trade target`0: `c" .. safe(App.state.tradeTarget) end, true),
        Bc("Add World Locks", "tw", 242, true), Bc("Add Diamond Locks", "td", 1796, true),
        Bc("Add Blue Gem Locks", "tb", 7188, true), Bc("Add Black Gem Locks", "tbl", 11550, true),
        Bc("Add ALL locks", "tall", 7188), Bc("Clear the trade", "tclear", 7188),
    } end)
    def("auto", "Automation", 7068, "main", function() return {
        H("AUTO FISH"),
        T("Auto Fish", function() return App.state.fish.enabled end, function() Panel.dialogs.run("autofish") end),
        X(function() return "`9Casts`0: `c" .. App.state.fish.cast .. "   `9Caught`0: `c" .. App.state.fish.caught .. "   `9State`0: `c" .. App.state.fish.state end, true),
        cfgNum("fb", "Bait item ID", "FishBait"),
        C("Cast direction", function() return App.prefs.FishDir == 1 and "right" or "left" end, function() App.settings.set("FishDir", App.prefs.FishDir % 2 + 1) end),
        H("SURGERY"),
        T("Auto surgery (wrench the patient)", function() return Gadgets.surg.on end, function() Panel.dialogs.run("surg") end),
        Ix("sn", "`wBatch size", "100", 5),
        B("Start a batch", function(f) Panel.dialogs.run("surg", tostring(tonumber(f.sn) or 100)) end, 7068),
        X(function() return "`9Done`0: `c" .. Gadgets.surg.done .. "/" .. Gadgets.surg.target end, true),
        H("MAGPLANTS"),
        B("Scan every Magplant", function() World.startMagScan() end, 5638),
        X(function() return App.state.mag.running and ("`9Scanning`0: `c" .. App.state.mag.progress) or "`8Idle" end, true),
        X(function() return safe(App.state.mag.report) end, true),
        H("OTHER"),
        Bc("Buy 250 Chandeliers (SHOPY)", "buychand", 340),
    } end)
    def("tools", "Calculator & Items", 112, "main", function()
        local l = {
            H("CALCULATOR"),
            Ix("calc", "`wExpression (+ - * / % and brackets)", "", 60),
            B("Calculate", function(f) Util.runCalc(f.calc or "") end, 112),
            X(function() return "`9Result`0: `2" .. safe(App.state.calcResult) end),
        }
        for _, h in ipairs(App.state.calcHistory) do l[#l + 1] = X("`8" .. safe(h), true) end
        l[#l + 1] = H("ITEM DATABASE")
        l[#l + 1] = Ix("itm", "`wItem name or ID", "", 40)
        l[#l + 1] = B("Search items", function(f) Tracker.searchItems(f.itm or "") end, 6128)
        for line in tostring(App.state.itemResults):gmatch("[^\n]+") do l[#l + 1] = X("`w" .. safe(line), true) end
        return l
    end)
    def("chat", "Chat & Skin", 11550, "main", function()
        local l = {
            H("CHAT STYLE (applies to what you type)"),
            C("Text colour", function() return Social.COLOR_NAMES[App.prefs.ColorIdx] end, function() App.settings.set("ColorIdx", App.prefs.ColorIdx % #Social.COLOR_NAMES + 1) end),
            X(function() return "`9Preview`0: " .. safe(Social.decorateChat("hello") or "hello") end, true),
            H("SKIN"),
        }
        for _, p in ipairs(Social.SKIN_PRESETS) do
            local pp = p
            l[#l + 1] = B("`wSkin: `c" .. pp[1], function() Social.setSkin(pp[2], pp[3], pp[4]) end)
        end
        return l
    end)
    local function ledgerItems(mode, arg)
        local l = {}
        for _, line in ipairs(Tracker.ledgerLines(mode, arg)) do l[#l + 1] = X(safe(line), true) end
        return l
    end
    local function logsPage(id, title, icon, mode, arg)
        def(id, title, icon, "logs", function()
            local l = { X(function() return Tracker.ledgerSummary() end, true) }
            for _, it in ipairs(ledgerItems(mode, arg)) do l[#l + 1] = it end
            l[#l + 1] = B("Clear ledger", function() Panel.dialogs.run("logs", "clear") end, 6128)
            return l
        end)
    end
    logsPage("logs_col", "Collected", 242, "collected", "40")
    logsPage("logs_drop", "Dropped", 1796, "drops", "40")
    logsPage("logs_recent", "Recent Events", 6128, "recent", "30")
    logsPage("logs_world", "This World", 1436, "world", "25")
    logsPage("logs_worlds", "Worlds", 1436, "worlds", "25")
    def("logs_sys", "System Logs", 6128, "logs", function()
        local l = {}
        local function add(title, cat, n, color)
            l[#l + 1] = H(title)
            local any = false
            for i = 1, n do
                local e = Tracker.LOGS[cat][i]
                if e then any = true; l[#l + 1] = X("`8" .. e.at .. " " .. color .. safe(e.msg):sub(1, 80) .. (e.count > 1 and (" `8x" .. e.count) or ""), true) end
            end
            if not any then l[#l + 1] = X("`8Nothing here.", true) end
        end
        add("GENERAL", "General", 8, "`w"); add("COMMANDS", "Commands", 6, "`c"); add("INVENTORY", "Inventory", 8, "`w")
        add("CASINO SPINS", "Casino", 6, "`w"); add("ERRORS", "Errors", 6, "`4")
        l[#l + 1] = B("Clear system logs", function() for k in pairs(Tracker.LOGS) do Tracker.LOGS[k] = {} end end, 6128)
        return l
    end)
    def("logs", "Logs", 6128, "main", function()
        local L = Tracker.LEDGER
        local l = {
            X(function() return Tracker.ledgerSummary() end),
            X(function()
                local parts = {}
                for _, label in ipairs(Tracker.collect.LABELS) do
                    local n = 0
                    for item, c in pairs(Tracker.LEDGER.totals.Collected) do if item:find(label, 1, true) then n = n + c end end
                    if n > 0 then parts[#parts + 1] = n .. " " .. label end
                end
                return #parts > 0 and ("`9Locks collected`0: `c" .. table.concat(parts, ", ")) or "`8No locks collected yet."
            end, true),
            H("DROPS & COLLECTION"),
            P("Collected items", "logs_col", 242),
            P("Dropped items", "logs_drop", 1796),
            P("Recent events", "logs_recent", 6128),
            P("This world", "logs_world", 1436),
            P("All worlds", "logs_worlds", 1436),
            H("OTHER LOGS"),
            P("System logs (general, commands, errors, casino)", "logs_sys", 6128),
            H("MANAGE"),
            B("Clear ledger", function() Panel.dialogs.run("logs", "clear") end, 6128),
            B("Clear everything", function() for k in pairs(Tracker.LOGS) do Tracker.LOGS[k] = {} end; Tracker.ledgerReset() end, 6128),
            X("`8Typed: /logs collected, drops, recent, world, worlds, system, console", true),
        }
        return l
    end)
    def("commands", "Commands", 6128, "main", function()
        local q = Panel.dialogs.query:lower()
        local l = {
            X(function() return "`9" .. #App.commandList .. " commands available" end),
            H("RUN OR SEARCH"),
            I("q", "`wSearch commands", function() return Panel.dialogs.query end, function(v) Panel.dialogs.query = v end, 24),
            Ix("run", "`wRun a command (e.g. /path 10 20)", "", 60),
            B("Run it", function(f) local c = Util.clip(f.run or ""); local nm, rest = c:match("^/?(%w+)%s*(.*)$"); if nm then Panel.dialogs.run(nm:lower(), Util.clip(rest)) else App.print("`4Type a command first, for example /path 10 20.") end end, 6128),
            Bc("Full command list", "shifthelp", 6128, false, true),
            H(q == "" and "A FEW TO TRY" or ("MATCHING '" .. safe(Panel.dialogs.query) .. "'")),
        }
        local shown = 0
        for _, c in ipairs(App.commandList) do
            local hit = q == "" and shown < 10 or (q ~= "" and (c.name:find(q, 1, true) or c.desc:lower():find(q, 1, true)))
            if hit and shown < 25 then
                shown = shown + 1
                l[#l + 1] = X("`b" .. safe(c.usage) .. " `w- " .. safe(c.desc), true)
            end
        end
        if shown == 0 then l[#l + 1] = X("`8Nothing matched.", true) end
        return l
    end)
    def("settings", "Settings", 5770, "main", function() return {
        H("PANEL"),
        T("ImGui panel visible", function() return App.prefs.ShowWindow end, function() Panel.dialogs.run("imgui") end),
        T("Show panel on start", function() return App.prefs.ShowWindow end, function(v) App.settings.set("ShowWindow", v) end),
        H("FILTERS"),
        Tc("Hide spam messages", "hidespammer", function() return App.prefs.MessageFilter end),
        cfgText("fk", "`wHide keywords (comma separated)", "FilterKeywords", 120),
        H("SESSION"),
        B("Reset every setting to default", function()
            App.settings.reset()
            for _, t in ipairs(App.GENERAL) do if t.apply then pcall(t.apply, false) end end
            App.print("Settings reset.")
        end, 5770),
        B("Unload Shift Proxy", function() App.state.unloaded = true end, 5770, true),
        X("`8Settings last for this run only: the CGT API has no file storage.", true),
    } end)
    def("about", "About", 242, "main", function() return {
        X("`4SHIFT `wPROXY `8v" .. App.info.version),
        X("`9Edition`0: `c" .. App.info.edition),
        X("`9API`0: `c" .. App.info.api),
        X(function() return "`9Access`0: `2" .. safe(App.state.authStatus) end),
        X(function() return "`9Uptime`0: `c" .. Util.span(Script.GetTime() - App.state.startedAt) end),
        X("`9Commands`0: `c" .. #App.commandList),
        X(function() return "`9Menu banner`0: " .. (Panel.dialogs.assets.banner and "`2found" or "`8not installed") .. "   `9Logo`0: " .. (Panel.dialogs.assets.logo and "`2found" or "`8not installed") end),
        B("Re-check banner/logo files", function() Panel.dialogs.probe(); App.print("Banner: " .. (Panel.dialogs.assets.banner and "`2found" or "`8not installed") .. "`w  Logo: " .. (Panel.dialogs.assets.logo and "`2found" or "`8not installed")) end),
        Bc("Discord", "discord", 242),
        X("`8Network use: whitelist, cloud settings, translate and your webhooks.", true),
    } end)
    def("ptht", "PTHT & PNB", 5640, "main", function()
        local P, a = World.ptht, World.autos
        return {
            X(function() return "`9PTHT`0: " .. (P.job and ("`2" .. tostring(P.job.phase)) or "`4OFF") end),
            H("PTHT"),
            I("pseed", "`wSeed ID (from inventory or remote)", function() return P.seed end, function(v) P.seed = v:match("^%-?%d+$") or "" end, 8),
            numI("pgrow", "Grow time (seconds)", function() return P.grow end, function(n) P.grow = n end, 1, 2000000),
            numI("pdel", "Delay (ms)", function() return P.delay end, function(n) P.delay = n end, 100, 3000),
            X(function()
                local r = P.RAYS[P.ray] or P.RAYS.mray
                return "`wRay mode: `2" .. P.ray:upper() .. " `w(plant " .. r.plant .. ", break " .. r.harvest .. ")"
            end),
            B("MRAY (10 tiles)", function() P.ray = "mray" end),
            B("LRAY (place 3, break 7)", function() P.ray = "lray"; P.RAYS.lray.plant = 3 end),
            B("LRAY (place 4, break 7)", function() P.ray = "lray"; P.RAYS.lray.plant = 4 end),
            B("No ray (1 tile)", function() P.ray = "noray" end),
            T("Use Magplant Remote", function() return P.remote end, function(v) P.remote = v end),
            T("Use Ultra World Spray (skip waiting)", function() return P.spray end, function(v) P.spray = v end),
            T("Loop forever", function() return P.loop end, function(v) P.loop = v end),
            B("Start PTHT (plant + harvest)", function() P.start("full") end, nil, true),
            B("Plant only", function() P.start("plant") end, nil, true),
            B("Harvest only", function() P.start("harvest") end, nil, true),
            B("Stop PTHT", function() P.stop() end),
            H("PUNCH AND BUILD"),
            X("Stand, face the empty spot, then start.", true),
            Ix("block", "`wBlock ID", a.pnbId, 6),
            numI("pnbd", "Delay (ms)", function() return App.prefs.PnbDelay end, function(n) App.settings.set("PnbDelay", n) end, 200, 2000),
            B("Start punch and build", function(f) a.pnbId = f.block or ""; a.startPnb(f.block) end, nil, true),
            B("Stop punch and build", function() a.pnb = nil end),
        }
    end)
    local function render(id)
        local pg = Panel.dialogs.pages[id]
        local ok, items = pcall(pg.items)
        if not ok then
            Tracker.write("Errors", "Menu page " .. id .. ": " .. tostring(items))
            items = { X("`4This page failed to load, see Logs.") }
        end
        local lines = { "set_default_color|`o" }
        local function L(s) lines[#lines + 1] = s end
        if id == "main" and Panel.dialogs.assets.banner then
            L("add_image_button|shift_banner|" .. Panel.dialogs.BANNER .. "|bannerlayout|||")
        else
            L("add_label_with_icon|big|`4Shift `w" .. pg.title .. "|left|" .. pg.icon .. "|")
        end
        L("add_smalltext|" .. (id == "main" and ("`8v" .. App.info.version .. "  -  " .. App.info.edition) or ("`8Menu  >  " .. pg.title)) .. "|")
        L("add_spacer|small|")
        local shown, n, inIcons = {}, 0, false
        local function endIcons() if inIcons then L("add_button_with_icon||END_LIST|noflags|0||"); inIcons = false end end
        for _, it in ipairs(items) do
            local k = it.kind
            local isIcon = (k == "button" or k == "page") and it.icon and id == "main"
            if not isIcon then endIcons() end
            if k == "toggle" then
                local okg, v = pcall(it.get)
                if okg and v ~= nil then
                    n = n + 1; it.key = "cb" .. n; shown[#shown + 1] = it
                    L("add_checkbox|" .. it.key .. "|`w" .. safe(txt(it.label)) .. "|" .. (v and "1" or "0") .. "|")
                end
            elseif k == "button" or k == "page" then
                n = n + 1
                it.key = (k == "page") and ("pg_" .. it.id) or ("bt" .. n)
                shown[#shown + 1] = it
                local label = safe(txt(it.label))
                if isIcon then
                    local on = type(it.label) == "function" and label:find("`2ON", 1, true)
                    L("add_button_with_icon|" .. it.key .. "|" .. label .. "|" .. (on and "staticYellowFrame" or "staticBlueFrame") .. "|" .. it.icon .. "||")
                    inIcons = true
                else
                    L("add_button|" .. it.key .. "|" .. (k == "page" and "`w" or "") .. label .. "|noflags|0|0|")
                end
            elseif k == "text" then
                for line in tostring(txt(it.text)):gmatch("[^\n]+") do
                    L((it.small and "add_smalltext|" or "add_textbox|") .. safe(line) .. (it.small and "|" or "|left|"))
                end
            elseif k == "header" then
                L("add_spacer|small|")
                L("add_textbox|`4=== `w" .. safe(it.text) .. " `4===|left|")
            elseif k == "input" then
                it.key = "in_" .. it.id; shown[#shown + 1] = it
                local okg, v = pcall(it.get)
                L("add_text_input|" .. it.key .. "|" .. (it.label:sub(1, 1) == "`" and it.label or ("`w" .. it.label)) .. "|" .. safe(okg and v or "") .. "|" .. it.maxlen .. "|")
            end
        end
        endIcons()
        L("add_spacer|small|")
        if pg.parent then
            L("add_button|pg_" .. pg.parent .. "|`wBack|noflags|0|0|")
            if pg.parent ~= "main" then L("add_button|pg_main|`wHome|noflags|0|0|") end
        end
        L("add_button|rf|`wRefresh|noflags|0|0|")
        L("add_quick_exit|")
        L("end_dialog|shift_" .. id .. "|Close|Apply|")
        Panel.dialogs.cur = { id = id, items = shown }
        return table.concat(lines, "\n")
    end
    local core, more = Panel.dialogs.pages.auto.items, Panel.dialogs.pages.autos.items
    Panel.dialogs.pages.auto.items = function()
        local list = core()
        for _, it in ipairs(more()) do list[#list + 1] = it end
        return list
    end
    function Panel.dialogs.display(text, tries)
        tries = tries or 0
        local ok, queued = pcall(Client.ShowDialog, text)
        if ok and queued ~= false then return true end
        if tries < 12 then Panel.dialogs.later(250, function() Panel.dialogs.display(text, tries + 1) end) end
        return false
    end
    function Panel.dialogs.page(id)
        if not Panel.dialogs.pages[id] then id = "main" end
        local ok, text = pcall(render, id)
        if not ok then Tracker.write("Errors", "Menu render: " .. tostring(text)); App.print("`4Menu failed to open: " .. tostring(text)); return end
        Panel.dialogs.display(text)
    end
    local function guarded(label, fn, ...)
        local ok, e = pcall(fn, ...)
        if not ok then Tracker.write("Errors", "Menu '" .. safe(label) .. "': " .. tostring(e)) end
    end
    function Panel.dialogs.apply(cur, f, btn)
        for _, it in ipairs(cur.items) do
            if it.kind == "toggle" and f[it.key] ~= nil then
                local okg, have = pcall(it.get)
                if okg and (have and true or false) ~= (f[it.key] == "1") then guarded(txt(it.label), it.set, f[it.key] == "1") end
            elseif it.kind == "input" and it.apply and f[it.key] ~= nil then
                local okg, cv = pcall(it.get)
                local v = Util.clip(f[it.key])
                if v ~= Util.clip(tostring(okg and cv or "")) then guarded(it.label, it.apply, v) end
            end
        end
        local target = cur.id
        if btn:sub(1, 3) == "pg_" then
            target = btn:sub(4)
        elseif btn ~= "" and btn ~= "rf" and btn ~= "shift_banner" then
            local fields = {}
            for k, v in pairs(f) do fields[k] = v end
            for k, v in pairs(f) do
                if k:sub(1, 3) == "in_" then fields[k:sub(4)] = v end
            end
            for _, it in ipairs(cur.items) do
                if it.key == btn and it.fn then
                    guarded(txt(it.label), it.fn, fields)
                    if it.close then target = nil end
                    break
                end
            end
        end
        if target and App.state.unloaded then target = nil end
        if target then Panel.dialogs.later(250, function() Panel.dialogs.page(target) end) end
    end
    function Panel.dialogs.handle(text, buttonArg, valuesArg)
        local cur = Panel.dialogs.cur
        local f = {}
        local raw = ""
        if type(text) == "table" then
            for k, v in pairs(text) do
                if type(k) == "string" then f[k] = tostring(v or "") end
            end
            raw = tostring(text.dialog or text.dialogName or text.name or "")
        else
            raw = tostring(text or "")
            for k, v in raw:gmatch("([%w_]+)|([^\n|]*)") do f[k] = v end
        end
        if type(valuesArg) == "table" then
            for k, v in pairs(valuesArg) do if type(k) == "string" then f[k] = tostring(v or "") end end
        end
        if buttonArg ~= nil and f.buttonClicked == nil then f.buttonClicked = tostring(buttonArg) end
        local id = raw:match("dialog_name|shift_([%w_]+)") or raw:match("shift_([%w_]+)")
        if not id and cur then id = cur.id end
        if not id then return false end
        if not f.buttonClicked or f.buttonClicked == "" then
            local btn = raw:match("buttonClicked|([^\n|]+)")
            if btn then f.buttonClicked = btn end
        end
        local btn = tostring(f.buttonClicked or "")
        if not cur or cur.id ~= id then
            local target = btn:sub(1, 3) == "pg_" and btn:sub(4) or id
            if not Panel.dialogs.pages[target] then target = "main" end
            Panel.dialogs.later(0, function() Panel.dialogs.page(target) end)
            return true
        end
        Panel.dialogs.later(0, function() Panel.dialogs.apply(cur, f, btn) end)
        return true
    end
    function Panel.dialogs.probe()
        if type(Proton) ~= "table" or not Proton.Image then return end
        for key, path in pairs({ banner = Panel.dialogs.BANNER, logo = Panel.dialogs.LOGO }) do
            Panel.dialogs.assets[key] = false
            pcall(Proton.Remove, "sp_probe_" .. key)
            pcall(Proton.Image, "sp_probe_" .. key, { x = -100, y = -100, width = 8, height = 8, file = path, visible = false })
        end
    end
    function Panel.dialogs.onProton(id, op, success, err)
        local key = tostring(id):match("^sp_probe_(%a+)$")
        if not key or not tostring(op):find("create", 1, true) then return end
        Panel.dialogs.assets[key] = (tonumber(success) == 1 or success == true)
        pcall(Proton.Remove, id)
    end
end
App.command("shiftassets", "/shiftassets", "Check whether the custom banner/logo .rttex files are installed.", function()
    Panel.dialogs.probe()
    App.later(800, function()
        App.print("Banner (" .. Panel.dialogs.BANNER .. "): " .. (Panel.dialogs.assets.banner and "`2found" or "`4missing"))
        App.print("Logo (" .. Panel.dialogs.LOGO .. "): " .. (Panel.dialogs.assets.logo and "`2found" or "`4missing"))
    end)
end)
World.ptht = { job = nil, seed = "", grow = 3600, spray = false, remote = true, loop = true, mode = "full", delay = 100, ray = "mray" }
do
    local P = World.ptht
    local REMOTE, SPRAY = 5640, 12600
    P.RAYS = { mray = { plant = 10, harvest = 10 }, lray = { plant = 3, harvest = 7 }, noray = { plant = 1, harvest = 1 } }
    function P.stop(why)
        if not P.job then return end
        P.job = nil
        Arena.host.fly(false)
        App.alert(why or "PTHT stopped")
    end
    local function plantId()
        if P.remote and App.owned(REMOTE) > 0 then return REMOTE end
        local id = tonumber(P.seed)
        if id and App.owned(id) > 0 then return id end
        return nil
    end
    local function scan(harvest)
        local w = GetWorld()
        local list = {}
        local wide, high = w.width or 100, w.height or 60
        for x = 0, wide - 1 do
            local column = {}
            for y = 0, high - 2 do
                local fg = GetTile(x, y).fg
                if harvest then
                    local want = tonumber(P.seed)
                    if (want and fg == want) or (not want and fg > 0 and fg % 2 == 1) then column[#column + 1] = { x = x, y = y } end
                elseif fg == 0 and GetTile(x, y + 1).collidable and GetTile(x, y + 1).fg % 2 == 0 then
                    column[#column + 1] = { x = x, y = y }
                end
            end
            for i = 1, #column do list[#list + 1] = column[(x % 2 == 0) and i or (#column - i + 1)] end
        end
        local step = (P.RAYS[P.ray] or P.RAYS.mray)[harvest and "harvest" or "plant"]
        local ordered = {}
        for _, t in ipairs(list) do if t.x % step == 0 then ordered[#ordered + 1] = t end end
        for _, t in ipairs(list) do if t.x % step ~= 0 then ordered[#ordered + 1] = t end end
        return ordered
    end
    local function begin(phase)
        local j = P.job
        j.phase, j.list, j.i, j.tries = phase, scan(phase == "harvest"), 1, 0
        App.print((phase == "harvest" and "`2Harvesting " or "`2Planting ") .. "`w" .. #j.list .. " tiles")
    end
    function P.start(mode)
        local w = GetWorld()
        if not w or not World.tilePos() then App.print("`4Join a world first."); return end
        if mode ~= "harvest" and not plantId() then App.print("`4Hold the Magplant Remote or enter a seed ID you own."); return end
        P.job = { world = w.name, at = 0 }
        P.mode = mode
        Arena.host.fly(true)
        App.alert("PTHT started")
        begin(mode == "harvest" and "harvest" or "plant")
    end
    local function send(value, x, y)
        local me = GetLocal()
        if not me then return end
        SendPacketRaw(false, { type = 3, value = value, state = 32, x = x * 32, y = y * 32, px = x, py = y })
    end
    local function nextPhase(now)
        local j = P.job
        if j.phase == "plant" then
            if P.mode == "plant" then return P.stop("PTHT finished") end
            if P.spray and App.owned(SPRAY) > 0 then
                local me = World.tilePos()
                local tx, ty = World.tilePos()
                App.print("`2Spraying")
                send(SPRAY, tx, ty)
                j.phase, j.at = "spray", now + 800
            else
                j.phase, j.ready = "grow", now + P.grow * 1000
                App.print("`wWaiting for trees: `2" .. Util.span(P.grow * 1000))
            end
        elseif j.phase == "harvest" then
            if P.mode == "full" and P.loop then begin("plant") else P.stop("PTHT finished") end
        end
    end
    function P.tick(now)
        local j = P.job
        if not j or now < j.at then return end
        local w = GetWorld()
        if not w or w.name ~= j.world then return P.stop("PTHT stopped") end
        j.at = now + P.delay
        if j.phase == "spray" then
            SendPacket(2, "action|dialog_return\ndialog_name|ultraworldspray\n")
            j.phase, j.ready = "grow", now + 3000
            return
        end
        if j.phase == "grow" then
            if now >= j.ready then begin("harvest") end
            return
        end
        local spot = j.list[j.i]
        while spot do
            local fg = GetTile(spot.x, spot.y).fg
            local done
            if j.phase == "plant" then done = fg ~= 0 else done = fg == 0 end
            if not done and j.tries < 8 then break end
            j.i, j.tries = j.i + 1, 0
            spot = j.list[j.i]
        end
        if not spot then return nextPhase(now) end
        local tx, ty = World.tilePos()
        if not tx then return end
        if tx ~= spot.x or ty ~= spot.y then
            local dx, dy = spot.x - tx, spot.y - ty
            if math.abs(dx) + math.abs(dy) > 10 then
                if math.abs(dx) >= math.abs(dy) then World.snapTo(tx + (dx > 0 and 2 or -2), ty, 32)
                else World.snapTo(tx, ty + (dy > 0 and 2 or -2), 32) end
                j.at = now + 150
                return
            end
            World.snapTo(spot.x, spot.y, 32)
            j.at = now + (j.phase == "plant" and P.delay or P.delay + 150)
            return
        end
        if j.phase == "plant" then
            local id = plantId()
            if not id then return P.stop("`4Out of seeds or remote is empty") end
            send(id, spot.x, spot.y)
        else
            send(18, spot.x, spot.y)
        end
        j.tries = j.tries + 1
        j.at = now + (j.phase == "plant" and P.delay or P.delay + 150)
    end
end
App.command("ptht", "/ptht [full|plant|harvest|stop]", "PTHT: plant, wait or spray, then harvest.", function(a)
    local sub = Util.clip(a):lower()
    if sub == "" then Panel.dialogs.page("ptht")
    elseif sub == "stop" or sub == "off" then World.ptht.stop()
    elseif sub == "full" or sub == "plant" or sub == "harvest" then World.ptht.start(sub)
    else App.print("`4Usage: /ptht [full|plant|harvest|stop]") end
end)
App.command("pnb", "/pnb <block id>|off", "Punch and build on the tile you face.", function(a)
    local v = Util.clip(a):lower()
    if v == "" then Panel.dialogs.page("ptht")
    elseif v == "off" or v == "stop" then World.autos.pnb = nil; App.print("`4Punch and build stopped")
    else World.autos.pnbId = v; World.autos.startPnb(v) end
end)
App.command("indo", "/indo", "Switch the whole proxy between Indonesian and English.", function()
    App.settings.set("Indo", not App.prefs.Indo)
    App.settings.set("LingoMine", App.prefs.Indo and "id" or "en")
    App.settings.set("LingoTheirs", App.prefs.Indo and "en" or "id")
    if App.refreshLanguage then App.refreshLanguage() end
    App.alert(App.prefs.Indo and "`2Bahasa Indonesia aktif" or "`2English enabled")
end)
App.command("trans", "/trans [on|off|<lang>]", "Translate chat. /trans id sets their language.", function(a)
    local v, g = Util.clip(a):lower(), World.lingo
    if v:match("^%a%a$") and v ~= "on" then App.settings.set("LingoTheirs", v); v = "on" end
    if v == "off" then g.send, g.read, g.queue = false, false, {}
    elseif v == "on" or v == "" then
        local on = v == "on" or not (g.send or g.read)
        g.send, g.read = on, on
    else App.print("`4Usage: /trans [on|off|id|en]"); return end
    App.print((g.send or g.read) and ("`2Translate ON `w(" .. App.prefs.LingoMine .. " <-> " .. App.prefs.LingoTheirs .. ")") or "`4Translate OFF")
end)
function App.refreshLanguage()
    if not Panel.widgets then return end
    pcall(UI.Remove, Panel.windowId)
    Panel.widgets.bySection, Panel.widgets.handlers, Panel.dynamic = {}, {}, {}
    local section = App.state.section
    pcall(Panel.buildUI)
    pcall(Arena.showWindow, App.prefs.ShowWindow)
    pcall(Panel.setSection, section)
end
App.command("status", "/status", "Print where you are and which features are running.", function()
    local act = Panel.dialogs.activeList()
    App.print(Social.plain((function() local ok, w = pcall(GetWorld); return ok and w and w.name or "none" end)()) .. "  tile " .. tostring(select(1, World.tilePosAny()) or "-") .. "," .. tostring(select(2, World.tilePosAny()) or "-"))
    App.print("Running: " .. (#act > 0 and table.concat(act, ", ") or "nothing"))
end)
Social.body = {
    DEDUPE   = 600,
    ITEM     = 32,
    REACH_SQ = 1280,
    seen     = { packet = {}, body = {} },
}
function Social.body.seenRecently(source, netid)
    local t = Social.body.seen[source][netid]
    return t ~= nil and (Script.GetTime() - t) < Social.body.DEDUPE
end
function Social.body.handle(netid, source)
    netid = tonumber(netid)
    if not netid then return false end
    local me = Social.self()
    local myId = me and tonumber(me.netid)
    if myId and netid == myId then return false end
    if App.state.smodal then
        local function viewInv() Tracker.reply("dialog_name|popup\nnetID|" .. netid .. "|\nbuttonClicked|viewinv") end
        if App.prefs.WrenchMode == 0 then viewInv(); Social.body.seen[source][netid] = Script.GetTime(); return true end
        App.later(250, viewInv)
    end
    if App.prefs.WrenchMode ~= 0 and Social.runWrench(netid) then
        Social.body.seen[source][netid] = Script.GetTime()
        return true
    end
    return false
end
function Social.body.wanted() return App.prefs.WrenchMode ~= 0 or App.state.smodal end
function Social.body.selected()
    local ok, info = pcall(GetPlayerInfo)
    return ok and type(info) == "table" and type(info.backpack) == "table" and tonumber(info.backpack.selected) == Social.body.ITEM
end
function Social.body.target(x, y)
    if not x or not y then return nil end
    local me = Social.self()
    local myId = me and tonumber(me.netid)
    if not myId then return nil end
    local ok, list = pcall(Client.GetPlayers)
    if not ok or type(list) ~= "table" then return nil end
    local best, bestD
    for _, p in ipairs(list) do
        local id = type(p) == "table" and tonumber(p.netid) or nil
        local pp = type(p) == "table" and p.pos or nil
        local px, py = type(pp) == "table" and tonumber(pp.x), type(pp) == "table" and tonumber(pp.y)
        if id and px and py and id ~= myId then
            local d = (px - x) ^ 2 + (py - y) ^ 2
            if d <= Social.body.REACH_SQ and (not bestD or d < bestD) then best, bestD = id, d end
        end
    end
    return best
end
function Social.body.body(x, y)
    if not App.prefs.BodyWrench or not Social.body.wanted() or not Social.body.selected() then return false end
    local netid = Social.body.target(x, y)
    if not netid then return false end
    if Social.body.seenRecently("body", netid) or Social.body.seenRecently("packet", netid) then return true end
    return Social.body.handle(netid, "body")
end
Social.body.types = nil
App.okT, App.tTypes = pcall(function() return Input.GetTypes() end)
if App.okT and type(App.tTypes) == "table" then Social.body.types = App.tTypes end
function Social.body.onInput(kind, sx, sy)
    if not App.prefs.BodyWrench or not Social.body.types or kind ~= Social.body.types.PointerDown then return end
    sx, sy = tonumber(sx), tonumber(sy)
    if not sx or not sy or sx ~= sx or sy ~= sy or sx == math.huge or sy == math.huge then return end
    local ok, wx, wy = pcall(Client.ScreenToWorld, sx, sy)
    if not ok or not tonumber(wx) or not tonumber(wy) then return end
    Social.body.body(tonumber(wx), tonumber(wy))
end
Social.puller = { last = nil, run = 0, left = 0 }
function Social.puller.remember(netid)
    netid = tonumber(netid)
    local ok, list = pcall(Client.GetPlayers)
    if not netid or not ok or type(list) ~= "table" then return end
    for _, p in ipairs(list) do
        if p.netid == netid then
            Social.puller.last = { uid = tonumber(p.userid or p.userID), name = Util.displayName(p.name or "Player") }
            return
        end
    end
end
function Social.puller.again()
    local last = Social.puller.last
    if not last then App.print("`4Nobody has been pulled yet."); return end
    local ok, list = pcall(Client.GetPlayers)
    for _, p in ipairs(ok and type(list) == "table" and list or {}) do
        local same
        if last.uid then same = tonumber(p.userid or p.userID) == last.uid
        else same = Util.displayName(p.name or "") == last.name end
        if same then
            Social.auto.popup(p.netid, "pull")
            App.print("`2Pulled `w" .. last.name .. "`2 again.")
            return
        end
    end
    App.print("`4" .. last.name .. " is not in this world.")
end
function Social.puller.stop()
    Social.puller.run = Social.puller.run + 1
    Social.puller.left = 0
end
function Social.puller.everyone()
    if Social.puller.left > 0 then App.print("`4Pull all is already running."); return end
    local okm, me = pcall(GetLocal)
    local ok, list = pcall(Client.GetPlayers)
    if not okm or type(me) ~= "table" or not ok or type(list) ~= "table" then return end
    Social.puller.run = Social.puller.run + 1
    local run, n = Social.puller.run, 0
    for _, p in ipairs(list) do
        local netid, uid, name = p.netid, tonumber(p.userid or p.userID), p.name
        if netid ~= me.netid and not Social.auto.isBlocked(uid, name) then
            n = n + 1
            App.later((n - 1) * App.prefs.PullDelay, function()
                if Social.puller.run ~= run then return end
                Social.puller.left = Social.puller.left - 1
                Social.auto.popup(netid, "pull")
            end)
        end
    end
    Social.puller.left = n
    App.print(n > 0 and ("`2Pulling " .. n .. " player" .. (n == 1 and "" or "s") .. ".") or "`4No one to pull.")
end
World.autos = { pnb = nil, pnbId = "", lock = false, lockAt = 0, trash = nil, buy = nil }
function World.autos.stop()
    local a = World.autos
    a.pnb, a.lock, a.trash, a.buy = nil, false, nil, nil
end
function World.autos.busy()
    local a = World.autos
    return a.pnb ~= nil or a.lock or a.trash ~= nil or a.buy ~= nil
end
function World.autos.startPnb(value)
    local id = tonumber(value)
    local tx, ty = World.tilePos()
    local me, w = GetLocal(), GetWorld()
    if not id or not tx or not w or App.owned(id) < 1 then App.print("`4Enter a block ID you are holding."); return end
    World.autos.pnb = { id = id, x = tx + (me.isleft and -1 or 1), y = ty, world = w.name, at = 0 }
    App.print("`2Auto punch and build on.")
end
function World.autos.startTrash(value, keep)
    local list = {}
    for id in tostring(value or ""):gmatch("%d+") do
        id = tonumber(id)
        if not Arena.host.VAL[id] and id ~= 18 and id ~= 32 then list[#list + 1] = id end
    end
    if #list == 0 then App.print("`4Enter item IDs to trash. Locks are never trashed."); return end
    World.autos.trash = { list = list, keep = math.max(0, tonumber(keep) or 0), at = 0 }
    App.print("`2Auto trash on for " .. #list .. " item(s).")
end
function World.autos.startBuy(code, times)
    code = tostring(code or ""):match("^%s*([%w_]+)%s*$")
    times = math.floor(tonumber(times) or 0)
    if not code or times < 1 or times > 200 then App.print("`4Enter a store code and 1 to 200."); return end
    World.autos.buy = { code = code, left = times, at = 0 }
    App.print("`2Buying " .. code .. " x" .. times .. ".")
end
function World.autos.tick(now)
    local a = World.autos
    local p = a.pnb
    if p and now >= p.at then
        local w = GetWorld()
        local me = GetLocal()
        if not w or w.name ~= p.world then
            a.pnb = nil
        else
            local empty = GetTile(p.x, p.y).fg == 0
            if empty and App.owned(p.id) < 1 then
                a.pnb = nil
                App.print("`4Out of blocks.")
            else
                p.at = now + App.prefs.PnbDelay
                SendPacketRaw(false, { type = 3, value = empty and p.id or 18, x = me.pos.x, y = me.pos.y, px = p.x, py = p.y })
            end
        end
    end
    if a.lock and now >= a.lockAt then
        a.lockAt = now + 1500
        for _, id in ipairs({ 242, 1796, 7188 }) do
            if App.owned(id) >= 100 then
                local phone, noPhone = Arena.host.hostPhone()
                if not (id == 1796 and noPhone) then
                    Arena.host.compressSend(id, phone)
                    break
                end
            end
        end
    end
    local t = a.trash
    if t and now >= t.at then
        t.at = now + 1500
        for _, id in ipairs(t.list) do
            local extra = App.owned(id) - t.keep
            if extra > 0 then
                SendPacket(2, "action|dialog_return\ndialog_name|trash\nitem_trash|" .. id .. "|\nitem_count|" .. extra)
                break
            end
        end
    end
    local b = a.buy
    if b and now >= b.at then
        b.at = now + 1000
        b.left = b.left - 1
        SendPacket(2, "action|buy\nitem|" .. b.code)
        if b.left <= 0 then
            a.buy = nil
            App.print("`2Auto buy finished.")
        end
    end
end
World.farm = { hunt = nil, reap = nil, loop = nil, drop = nil }
function World.farm.stop()
    local f = World.farm
    f.hunt, f.reap, f.loop, f.drop = nil, nil, nil, nil
end
function World.farm.busy()
    local f = World.farm
    return f.hunt ~= nil or f.reap ~= nil or f.loop ~= nil or f.drop ~= nil
end
function World.farm.trees(row)
    local w = GetWorld()
    local list = {}
    for y = 0, (w.height or 60) - 1 do
        if not row or row == y then
            for x = 0, (w.width or 100) - 1 do
                local fg = GetTile(x, y).fg
                if fg > 0 and fg % 2 == 1 then list[#list + 1] = { x = x, y = y } end
            end
        end
    end
    return list
end
function World.farm.harvest(list)
    local w = GetWorld()
    if not w or #list == 0 then App.print("`4No trees found."); return end
    World.farm.reap = { list = list, i = 1, at = 0, walk = 0, world = w.name }
    App.print("`2Harvesting " .. #list .. " trees.")
end
function World.farm.reapTick(now)
    local r = World.farm.reap
    if now < r.at then return end
    local spot, w = r.list[r.i], GetWorld()
    local tx, ty = World.tilePos()
    if not spot or not tx or not w or w.name ~= r.world then
        World.farm.reap = nil
        App.print("`2Harvest pass finished.")
        return
    end
    r.at = now + 300
    if ty == spot.y and math.abs(tx - spot.x) <= 1 then
        local me = GetLocal()
        if GetTile(spot.x, spot.y).fg % 2 == 1 then
            SendPacketRaw(false, { type = 3, value = 18, x = me.pos.x, y = me.pos.y, px = spot.x, py = spot.y })
        end
        r.i, r.walk = r.i + 1, 0
    else
        r.walk = r.walk + 1
        if r.walk == 1 then FindPath(spot.x, spot.y) end
        if r.walk > 20 then r.i, r.walk = r.i + 1, 0 end
    end
end
function World.farm.startLoop(seed, count)
    World.act.sow(tostring(seed or "") .. " " .. tostring(count or ""))
    local job = World.more.sow
    local info = job and GetItemInfo(job.id)
    if not job or #job.list == 0 or not info or (info.growtime or 0) <= 0 then
        World.more.sow = nil
        App.print("`4Cannot start: need a seed with a known grow time and empty ground ahead.")
        return
    end
    World.farm.loop = { id = job.id, y = job.y, list = job.list, world = job.world, wait = info.growtime * 1000, phase = "plant", at = 0 }
end
function World.farm.loopTick(now)
    local l, w = World.farm.loop, GetWorld()
    if not w or w.name ~= l.world then World.farm.loop = nil; return end
    if l.phase == "plant" and not World.more.sow then
        l.phase, l.at = "grow", now + l.wait + 5000
        App.print("`wGrowing, ready in `2" .. math.ceil(l.wait / 60000) .. "`w min.")
    elseif l.phase == "grow" and now >= l.at then
        local spots = {}
        for _, x in ipairs(l.list) do spots[#spots + 1] = { x = x, y = l.y } end
        World.farm.harvest(spots)
        l.phase = "reap"
    elseif l.phase == "reap" and not World.farm.reap then
        if App.owned(l.id) < 1 then
            World.farm.loop = nil
            App.print("`4Farm stopped: out of seeds.")
            return
        end
        World.more.sow = { id = l.id, y = l.y, list = l.list, i = 1, at = now + 2000, walk = 0, done = 0, world = l.world }
        l.phase = "plant"
    end
end
function World.farm.startHunt(autoBuy)
    World.farm.hunt = { buy = autoBuy, at = 0, queue = {}, ring = 0, best = 0, found = 0, alive = App.owned(2204) }
    App.print("`2Auto geiger on. Wear the counter.")
end
function World.farm.signal(packet)
    local h = World.farm.hunt
    if not h or type(packet) ~= "table" or packet.type ~= 17 then return end
    local level = packet.xspeed
    if level == 0 or level == 1 or level == 2 or level == 3 then h.ring = level end
end
function World.farm.grid()
    local w = GetWorld()
    local list = {}
    for row, y in ipairs({ 6, 14, 22, 30, 38, 46 }) do
        if y < (w.height or 60) then
            for step = 0, 11 do
                local column = row % 2 == 1 and step or 11 - step
                local x = 4 + column * 8
                if x < (w.width or 100) then list[#list + 1] = { x = x, y = y } end
            end
        end
    end
    return list
end
function World.farm.huntTick(now)
    local h = World.farm.hunt
    local alive = App.owned(2204)
    if alive < h.alive then
        h.found = h.found + 1
        h.queue, h.ring, h.best = {}, 0, 0
        App.print("`2Geiger find #" .. h.found)
    end
    h.alive = alive
    if now < h.at then return end
    if alive < 1 then
        if h.buy then
            h.at = now + 3000
            h.buy = false
            SendPacket(2, "action|buy\nitem|buy_geigercounter")
        else
            World.farm.hunt = nil
            App.print("`4No live geiger counter.")
        end
        return
    end
    local tx, ty = World.tilePos()
    if not tx then return end
    if h.ring == 3 then h.at = now + 500; return end
    if h.ring > h.best then
        h.best = h.ring
        local reach = h.ring == 1 and 5 or 2
        h.queue = {}
        for _, d in ipairs({ { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 }, { 1, 1 }, { -1, -1 }, { 1, -1 }, { -1, 1 } }) do
            h.queue[#h.queue + 1] = { x = tx + d[1] * reach, y = ty + d[2] * reach }
        end
    end
    if #h.queue == 0 then h.queue, h.best = World.farm.grid(), 0 end
    local w = GetWorld()
    while #h.queue > 0 do
        local p = table.remove(h.queue, 1)
        if p.x >= 0 and p.y >= 0 and p.x < (w.width or 100) and p.y < (w.height or 60) and CheckPath(p.x, p.y) then
            h.ring = 0
            h.at = now + 2800
            FindPath(p.x, p.y)
            return
        end
    end
    h.at = now + 1000
end
function World.farm.startDrop(item, keep)
    local id = tonumber(item)
    if not id then App.print("`4Enter an item ID."); return end
    World.farm.drop = { id = id, keep = math.max(0, tonumber(keep) or 0), at = 0 }
    App.print("`2Auto drop on.")
end
function World.farm.tick(now)
    local f = World.farm
    if f.hunt then f.huntTick(now) end
    if f.reap then f.reapTick(now) end
    if f.loop then f.loopTick(now) end
    local d = f.drop
    if d and now >= d.at then
        d.at = now + 2000
        local extra = App.owned(d.id) - d.keep
        if extra > 0 then
            SendPacket(2, "action|dialog_return\ndialog_name|drop\nitem_drop|" .. d.id .. "|\nitem_count|" .. extra)
        end
    end
end
World.act = {}
World.extra = { rainbow = false, collect = false, hue = 0, skinAt = 0, collectAt = 0 }
function World.extra.stop()
    World.extra.rainbow, World.extra.collect = false, false
end
function World.extra.colorAt(hue)
    local function channel(offset)
        local k = (offset + hue / 60) % 6
        return math.floor(255 * (1 - math.max(0, math.min(k, 4 - k, 1))))
    end
    return channel(5), channel(3), channel(1)
end
function World.extra.tick(now)
    local x = World.extra
    if x.rainbow and now >= x.skinAt then
        x.skinAt = now + App.prefs.RainbowDelay
        x.hue = (x.hue + 30) % 360
        Social.setSkin(x.colorAt(x.hue))
    end
    if x.collect and not App.prefs.AntiPickup and now >= x.collectAt then
        x.collectAt = now + App.prefs.CollectDelay
        local me = GetLocal()
        if type(me) ~= "table" or not me.pos then return end
        local sent = 0
        for _, o in ipairs(Client.GetObjects() or {}) do
            if math.abs(o.pos.x - me.pos.x) <= App.prefs.CollectRange * 32 and math.abs(o.pos.y - me.pos.y) <= App.prefs.CollectRange * 32 then
                SendPacketRaw(false, { type = 11, value = o.oid, x = o.pos.x, y = o.pos.y })
                sent = sent + 1
                if sent >= 10 then break end
            end
        end
    end
end
World.act.rbskin = (function()
    World.extra.rainbow = not World.extra.rainbow
    App.print(World.extra.rainbow and "`2Rainbow skin on." or "`4Rainbow skin off.")
end)
World.act.collect = (function()
    World.extra.collect = not World.extra.collect
    App.print(World.extra.collect and "`2Auto collect on." or "`4Auto collect off.")
    if World.extra.collect and App.prefs.AntiPickup then App.print("`4Turn off Anti-Pickup first.") end
end)
World.act.res = (function() SendPacket(2, "action|respawn") end)
World.act.relog = (function()
    local w = GetWorld()
    local name = type(w) == "table" and w.name
    if not name or name == "" or name == "EXIT" then App.print("`4You are not in a world."); return end
    SendPacket(3, "action|quit_to_exit")
    App.later(2000, function() SendPacket(3, "action|join_request\nname|" .. name .. "\ninvitedWorld|0") end)
end)
World.act.fps = (function(a)
    local n = tonumber(Util.clip(a))
    if not n or n < 0 or n > 1000 or not SetFPSLimit then App.print("`4FPS must be 0 to 1000."); return end
    SetFPSLimit(math.floor(n))
    App.print("`2FPS limit: `w" .. math.floor(n))
end)
World.more = { tag = nil, tagAt = 0, sow = nil, buff = nil, rejoin = false, home = nil, joinAt = 0, tries = 0 }
function World.more.stop()
    local m = World.more
    m.sow, m.buff, m.rejoin = nil, nil, false
    World.lingo.send, World.lingo.read, World.lingo.queue = false, false, {}
end
function World.more.busy()
    local m = World.more
    return m.sow ~= nil or m.buff ~= nil or m.rejoin or World.lingo.send or World.lingo.read
end
function World.more.unquote(text, from)
    local out, i = {}, from
    local plain = { n = "\n", t = " ", r = "", ['"'] = '"', ["\\"] = "\\", ["/"] = "/" }
    while i <= #text do
        local c = text:sub(i, i)
        if c == '"' then return table.concat(out), i end
        if c == "\\" then
            local e = text:sub(i + 1, i + 1)
            local hex = e == "u" and text:match("^%x%x%x%x", i + 2)
            if hex then
                local code = tonumber(hex, 16)
                out[#out + 1] = (code >= 0xD800 and code <= 0xDFFF) and "?" or utf8.char(code)
                i = i + 6
            else
                out[#out + 1] = plain[e] or e
                i = i + 2
            end
        else
            out[#out + 1] = c
            i = i + 1
        end
    end
    return table.concat(out), i
end
function World.more.translate(lang, text)
    local query = text:gsub("[^%w]", function(c) return string.format("%%%02X", c:byte()) end)
    local url = "https://translate.googleapis.com/translate_a/single?client=gtx&sl=auto&dt=t&tl=" .. lang .. "&q=" .. query
    local ok, r = pcall(MakeRequest, url, "GET", { ["User-Agent"] = "Mozilla/5.0" }, "", 5000)
    if not ok or type(r) ~= "table" or r.status ~= 200 then ok, r = pcall(MakeRequest, url, "GET", {}, "", 5000) end
    if not ok or type(r) ~= "table" or r.status ~= 200 then return nil end
    local body, parts, at = r.content or "", {}, 3
    while body:sub(at, at + 1) == '["' do
        local piece, stop = World.more.unquote(body, at + 2)
        parts[#parts + 1] = piece
        local depth, i, quoted = 1, stop + 1, false
        while i <= #body and depth > 0 do
            local c = body:sub(i, i)
            if quoted then
                if c == "\\" then i = i + 1 elseif c == '"' then quoted = false end
            elseif c == '"' then quoted = true
            elseif c == "[" then depth = depth + 1
            elseif c == "]" then depth = depth - 1 end
            i = i + 1
        end
        at = body:sub(i, i) == "," and i + 1 or i
    end
    return #parts > 0 and table.concat(parts) or nil, body:match([[%]%s*,%s*null%s*,%s*"([%a%-]+)"]])
end
World.lingo = { send = false, read = false, mine = "en", theirs = "id", key = "AQ.Ab8RN6JOAlM2ki_cNY3IJOt85J_T_NjIJJHWquaWIOscKN92ZQ", model = "gemini-flash-latest", queue = {}, nextAt = 0 }
World.lingo.NAMES = { en = "English", id = "Indonesian", ms = "Malay", es = "Spanish", pt = "Portuguese", tl = "Filipino", th = "Thai", vi = "Vietnamese" }
function World.lingo.viaAI(text, from, to)
    local g = World.lingo
    local rule = "Translate the game chat message into " .. (g.NAMES[to] or to) .. ". Writing style: " .. App.prefs.LingoStyle .. ". Reply with the translation only."
    if from then rule = rule .. " If the message is already " .. (g.NAMES[to] or to) .. ", reply with exactly SKIP." end
    local function esc(v) return (v:gsub("\\", "\\\\"):gsub('"', '\\"'):gsub("%c", " ")) end
    local body = '{"system_instruction":{"parts":[{"text":"' .. esc(rule) .. '"}]},"contents":[{"parts":[{"text":"' .. esc(text) .. '"}]}]}'
    local url = "https://generativelanguage.googleapis.com/v1beta/models/" .. App.prefs.LingoModel .. ":generateContent"
    local ok, r = pcall(MakeRequest, url, "POST", { ["x-goog-api-key"] = g.key, ["Content-Type"] = "application/json" }, body, 6000)
    if not ok or type(r) ~= "table" or r.status ~= 200 then return nil end
    local _, at = (r.content or ""):find('"text"%s*:%s*"')
    if not at then return nil end
    local out = Util.clip((World.more.unquote(r.content, at + 1):gsub("[\r\n]+", " ")))
    return out ~= "" and out or nil
end
function World.lingo.convert(text, from, to)
    if World.lingo.key ~= "" then
        local out = World.lingo.viaAI(text, from, to)
        if out == "SKIP" then return nil, true end
        if out then return out end
    end
    local out, detected = World.more.translate(to, text)
    if from and detected == to then return nil, true end
    return out
end
function World.lingo.say(text)
    local g = World.lingo
    local out = g.convert(text, nil, App.prefs.LingoTheirs)
    if not out then App.print("`4Translation failed, sent your original text.") end
    out = out or text
    Social.speak(Social.decorateChat(out) or out, true)
end
function World.lingo.heard(netid, message)
    local g = World.lingo
    if not g.read then return end
    local me = GetLocal()
    local text = Util.clip((Social.plain(message):gsub("^%[[^%]]*%]%b()%s*:%s*", "")))
    if type(me) ~= "table" or netid == me.netid or #text < 3 or text:sub(1, 1) == "/" or not text:find("%a") then return end
    local p = GetPlayer(netid)
    if not p then return end
    if #g.queue >= 5 then table.remove(g.queue, 1) end
    g.queue[#g.queue + 1] = { who = Social.plain(p.name or "?"), text = text }
end
function World.lingo.tick(now)
    local g = World.lingo
    if now < g.nextAt or #g.queue == 0 then return end
    g.nextAt = now + 600
    local item = table.remove(g.queue, 1)
    local out = g.convert(item.text, App.prefs.LingoTheirs, App.prefs.LingoMine)
    if out and out:lower() ~= item.text:lower() then
        if App.prefs.LingoOriginal then out = out .. " `8(" .. item.text .. ")" end
        App.print("`" .. App.prefs.LingoColor:sub(1, 1) .. "[" .. item.who .. "] `w" .. out, true)
    end
end
function World.more.place(id, tx, ty)
    local me = GetLocal()
    SendPacketRaw(false, { type = 3, value = id, x = me.pos.x, y = me.pos.y, px = tx, py = ty })
end
function World.more.sowTick(now)
    local job = World.more.sow
    if now < job.at then return end
    local tx, ty = World.tilePos()
    local x = job.list[job.i]
    local w = GetWorld()
    if not x or not tx or not w or w.name ~= job.world or App.owned(job.id) < 1 then
        World.more.sow = nil
        App.print("`wPlanting finished: `2" .. job.done .. "`w placed.")
        return
    end
    job.at = now + App.prefs.SowDelay
    if ty == job.y and math.abs(tx - x) <= 1 then
        if GetTile(x, job.y).fg == 0 then
            World.more.place(job.id, x, job.y)
            job.done = job.done + 1
        end
        job.i, job.walk = job.i + 1, 0
    else
        job.walk = job.walk + 1
        if job.walk == 1 then FindPath(x, job.y) end
        if job.walk > 20 then job.i, job.walk = job.i + 1, 0 end
    end
end
function World.more.tick(now)
    local m = World.more
    if m.sow then m.sowTick(now) end
    World.lingo.tick(now)
    if now >= (m.worldAt or 0) then
        m.worldAt = now + 200
        local w = GetWorld()
        m.worldName = type(w) == "table" and w.name ~= "" and w.name ~= "EXIT" and w.name or nil
    end
    local name = m.worldName
    if m.buff and name and now >= m.buff.at then
        local tx, ty = World.tilePos()
        if App.owned(m.buff.id) < 1 then
            m.buff = nil
            App.print("`4Auto buff stopped: item ran out.")
        elseif tx then
            m.buff.at = now + m.buff.every
            m.place(m.buff.id, tx, ty)
        end
    end
    if m.rejoin then
        if name then
            m.home, m.tries = name, 0
        elseif m.home and now >= m.joinAt then
            m.joinAt = now + 8000
            m.tries = m.tries + 1
            if m.tries > 5 then
                m.rejoin = false
                App.print("`4Auto rejoin gave up.")
            else
                SendPacket(3, "action|join_request\nname|" .. m.home .. "\ninvitedWorld|0")
            end
        end
    end
    if m.tag and name and now >= m.tagAt then
        m.tagAt = now + 5000
        local me = GetLocal()
        SendVariantList({ [0] = "OnNameChanged", [1] = m.tag }, me.netid)
    end
end
World.act.tag = (function(a)
    local text = Util.clip(a):gsub("[\r\n|]", ""):sub(1, 40)
    local me = GetLocal()
    if text == "" then App.print("`4Enter a name."); return end
    if text:lower() == "off" then
        if World.more.tag then
            SendVariantList({ [0] = "OnNameChanged", [1] = World.more.real }, me.netid)
        end
        World.more.tag = nil
    else
        World.more.real = World.more.tag and World.more.real or me.name
        World.more.tag, World.more.tagAt = text, 0
    end
end)
World.act.sow = (function(a)
    local id, count = Util.clip(a):match("^(%d+)%s*(%d*)$")
    local tx, ty = World.tilePos()
    local w, me = GetWorld(), GetLocal()
    id, count = tonumber(id), math.min(tonumber(count) or 10, 100)
    if not id or not tx or not w then App.print("`4Enter a seed ID."); return end
    if App.owned(id) < 1 then App.print("`4You do not have that seed."); return end
    local step, list = me.isleft and -1 or 1, {}
    for n = 1, count do
        local x = tx + n * step
        if x >= 0 and x < (w.width or 100) and GetTile(x, ty).fg == 0 and GetTile(x, ty + 1).collidable then
            list[#list + 1] = x
        end
    end
    World.more.sow = { id = id, y = ty, list = list, i = 1, at = 0, walk = 0, done = 0, world = w.name }
end)
World.act.buff = (function(a)
    if Util.clip(a):lower() == "off" then World.more.buff = nil; App.print("`4Auto buff off."); return end
    local id, mins = Util.clip(a):match("^(%d+)%s+(%d+)$")
    id, mins = tonumber(id), tonumber(mins)
    if not id or not mins or mins < 1 then App.print("`4Enter an item ID and minutes."); return end
    World.more.buff = { id = id, every = mins * 60000, at = 0 }
    App.print("`2Auto buff on.")
end)
World.act.rejoin = (function()
    local m = World.more
    m.rejoin, m.home, m.tries, m.joinAt = not m.rejoin, nil, 0, 0
    App.print(m.rejoin and "`2Auto rejoin on. Turn it off before leaving." or "`4Auto rejoin off.")
end)
World.act.drops = (function()
    local totals, ids = {}, {}
    for _, o in ipairs(World.objectsList()) do
        if not totals[o.id] then ids[#ids + 1] = o.id end
        totals[o.id] = (totals[o.id] or 0) + (o.amount or 1)
    end
    table.sort(ids, function(x, y) return totals[x] > totals[y] end)
    if #ids == 0 then App.print("`wNothing on the floor."); return end
    for n = 1, math.min(#ids, 10) do
        local info = GetItemInfo(ids[n])
        App.print("`w" .. (info and info.name or ids[n]) .. ": `2" .. totals[ids[n]])
    end
end)
World.act.repull = (Social.puller.again)
World.act.pullall = (function(a)
    if Util.clip(a):lower() == "stop" then Social.puller.stop(); App.print("`2Pull all stopped.") else Social.puller.everyone() end
end)
World.act.tax = (function(a)
    local amount, rate = Util.clip(a):match("^(%d+)%s*([%d%.]*)$")
    amount, rate = tonumber(amount), rate == "" and 5 or tonumber(rate)
    if not amount or not rate or rate > 100 then App.print("`4Enter an amount and a percent."); return end
    local cut = math.ceil(amount * rate / 100)
    App.print("`wTax: `4" .. Util.commas(cut) .. "`w  Left: `2" .. Util.commas(amount - cut))
end)
function App.parse(text)
    local name, args = tostring(text or ""):match("^/?(%w+)%s*(.*)$")
    if name then
        local key = name:lower()
        if App.commands[key] then return key, Util.clip(args) end
    end
    return nil
end
function App.execute(text)
    local key, args = App.parse(text)
    if key then
        local ok, err = pcall(App.commands[key], args)
        Tracker.write("Commands", "/" .. key .. (ok and "" or (" failed: " .. tostring(err))))
        if not ok then Tracker.write("Errors", tostring(err)) end
        return true
    end
    return false
end
function App.outgoing(kind, packet)
    if type(packet) ~= "string" then return false end
    if packet:find("action|dialog_return", 1, true) and packet:find("dialog_name|shift_", 1, true) then
        if Panel.dialogs and Panel.dialogs.handle and Panel.dialogs.handle(packet) then return true end
    end
    Gadgets.wrench(packet)
    local text = packet:match("^action|input\n|text|(.*)$")
    if text then
        App.state.chatSeen = (App.state.chatSeen or 0) + 1
        if text:sub(1, 1) == "/" then
            if App.parse(text) then
                App.later(0, function() App.execute(text) end)
                return true
            end
            return false
        end
        if World.lingo.send then
            App.later(0, function() World.lingo.say(text) end)
            return true
        end
        local decorated = Social.decorateChat(text)
        if decorated then
            App.later(0, function() Social.speak(decorated, true) end)
            return true
        end
        return false
    end
    local netid = packet:match("^action|wrench\n|netid|(%d+)")
    if netid then
        if Social.body.seenRecently("body", tonumber(netid)) then return true end
        if Social.body.handle(netid, "packet") then return true end
    end
    if packet:find("dialog_name|drop", 1, true) then
        local id, count = packet:match("item_drop|(%d+)"), packet:match("item_count|(%d+)")
        if id and count then
            App.later(0, function()
                local ok, info = pcall(GetItemInfo, tonumber(id))
                local iname = (ok and info and info.name) or ("Item " .. id)
                Tracker.write("Inventory", "Dropped " .. count .. " " .. iname)
                Tracker.record("Dropped", iname, count)
            end)
        end
    end
    return false
end
Gadgets = {
    zoom = false, zoomKey = "mstate", spawnSkip = 0, spawnSkipUntil = 0,
    surgLog = false, disp = nil, gemCount = true,
    DISPLAY = { [1422] = true, [2488] = true, [3794] = true },
    dispCache = {},
}
function Gadgets.isDisplay(fg)
    fg = tonumber(fg) or 0
    if fg <= 0 then return false end
    if Gadgets.DISPLAY[fg] then return true end
    local cached = Gadgets.dispCache[fg]
    if cached ~= nil then return cached end
    local ok, info = pcall(GetItemInfo, fg)
    local isD = (ok and type(info) == "table" and type(info.name) == "string" and info.name:lower():find("display", 1, true) ~= nil)
    Gadgets.dispCache[fg] = isD
    return isD
end
function Gadgets.gems(x, y)
    if not Gadgets.gemCount then return end
    local total = 0
    for _, o in ipairs(World.objectsList()) do
        if o and o.pos then
            local ox, oy = World.objTile(o)
            if o.id == 112 and ox == x and oy == y then total = total + (tonumber(o.amount) or 0) end
        end
    end
    if total == 0 then return end
    local key, now = x .. ":" .. y .. ":" .. total, Script.GetTime()
    if Gadgets.gemKey == key and now - (Gadgets.gemAt or 0) < 3000 then return end
    Gadgets.gemKey, Gadgets.gemAt = key, now
    App.later(0, function() Social.speak("`2" .. total .. " Gems") end)
end
Shelf = { hop = false, gen = 0 }
function Shelf.moveTo(px, py)
    pcall(SetLocalPos, px, py)
    local me = Social.self()
    SendPacketRaw(false, { type = 0, netid = me and me.netid or 0, x = px, y = py, px = -1, py = -1, state = 32, extrasize = 0 })
end
function Shelf.back(b)
    if b and b.x and b.y then Shelf.moveTo(b.x, b.y) end
end
function Shelf.wrench(x, y, mode)
    local me = Social.self()
    if not me or not me.pos then return end
    local ax, ay = me.pos.x, me.pos.y
    if mode == 2 then ax, ay = x * 32, y * 32 end
    SendPacketRaw(false, { type = 3, value = 32, px = x, py = y, x = ax, y = ay, netid = me.netid or 0 })
end
function Shelf.neighbour(x, y)
    local okw, w = pcall(GetWorld)
    if not okw or type(w) ~= "table" or not w.width then return nil end
    for _, off in ipairs({ { 0, -1 }, { -1, 0 }, { 1, 0 }, { 0, 1 } }) do
        local nx, ny = x + off[1], y + off[2]
        if nx >= 0 and ny >= 0 and nx < w.width and ny < w.height then
            local ok, t = pcall(GetTile, nx, ny)
            if ok and type(t) == "table" and ((tonumber(t.fg) or 0) == 0 or not t.collidable) then return nx, ny end
        end
    end
end
function Gadgets.takeLocks(x, y)
    local n = 0
    for _, o in ipairs(World.objectsList()) do
        if o and o.pos and Arena.host.VAL[o.id] then
            local ox, oy = World.objTile(o)
            if ox == x and oy == y then
                SendPacketRaw(false, { type = 11, value = o.oid, x = o.pos.x, y = o.pos.y })
                n = n + (tonumber(o.amount) or 1)
            end
        end
    end
    return n
end
function Gadgets.openDisplay(x, y)
    if not App.prefs.FastDisp then return false end
    if not x or not y or x < 0 or y < 0 then return false end
    local me = Social.self()
    if not me or not me.pos then return false end
    local ok, t = pcall(GetTile, x, y)
    if not ok or type(t) ~= "table" or not Gadgets.isDisplay(t.fg) then return false end
    local now = Script.GetTime()
    local d = Gadgets.disp
    if d and d.x == x and d.y == y and now - d.at < 600 then return true end
    Shelf.gen = Shelf.gen + 1
    local gen = Shelf.gen
    local origin = { x = me.pos.x, y = me.pos.y }
    Gadgets.disp = { x = x, y = y, at = now, gen = gen }
    local function alive()
        local c = Gadgets.disp
        return c ~= nil and c.gen == gen
    end
    local function stage(n)
        if not alive() then return end
        Gadgets.disp.at = Script.GetTime()
        if n == 0 then
            Gadgets.takeLocks(x, y)
            App.later(120, function() stage(1) end)
        elseif n == 1 then
            Shelf.wrench(x, y, 1)
            App.later(350, function() stage(2) end)
        elseif n == 2 then
            Shelf.wrench(x, y, 2)
            App.later(450, function() stage(3) end)
        elseif n == 3 and Shelf.hop then
            local hx, hy = Shelf.neighbour(x, y)
            if not hx then Gadgets.disp = nil; return end
            Gadgets.disp.back = origin
            Shelf.moveTo(hx * 32, hy * 32)
            App.later(180, function() if alive() then Shelf.wrench(x, y, 1) end end)
            App.later(700, function() stage(4) end)
        else
            local c = Gadgets.disp
            if c and c.back then Shelf.back(c.back) end
            Gadgets.disp = nil
            local left = Gadgets.takeLocks(x, y)
            if left == 0 then Tracker.write("General", "Display box did not answer at " .. x .. "," .. y) end
        end
    end
    App.later(0, function() stage(0) end)
    return true
end
function Gadgets.grabTile(x, y)
    if not App.prefs.FastDisp or not x or not y or x < 0 or y < 0 then return false end
    local ok, t = pcall(GetTile, x, y)
    if ok and type(t) == "table" and Gadgets.isDisplay(t.fg) then return false end
    return Gadgets.takeLocks(x, y) > 0
end
function Gadgets.punch(x, y)
    if not x or not y or x < 0 or y < 0 then return false end
    Gadgets.gems(x, y)
    if Gadgets.grabTile(x, y) then return true end
    return Gadgets.openDisplay(x, y)
end
function Gadgets.collectDisplayDrop(tx, ty)
    for _, delay in ipairs({ 150, 400, 800 }) do
        App.later(delay, function()
            Gadgets.takeLocks(tx, ty)
            for _, o in ipairs(World.objectsList()) do
                if o and o.pos then
                    local ox, oy = World.objTile(o)
                    if ox == tx and oy == ty then
                        SendPacketRaw(false, { type = 11, value = o.oid, x = o.pos.x, y = o.pos.y })
                    end
                end
            end
        end)
    end
end
function Gadgets.dialog(d)
    if Gadgets.surgLog then
        for line in d:gmatch("[^\n]+") do LogToConsole((line:gsub("`", "'"))) end
    end
    local at = Gadgets.disp
    if not at or Script.GetTime() - at.at > 3000 then return false end
    local lowAll = Social.plain(d):lower()
    local name, cancelBtn, acceptBtn = d:match("end_dialog|([^|\n]+)|([^|\n]*)|([^|\n]*)")
    if not name then name = d:match("end_dialog|([^|\n]+)") end
    if not name then return false end
    local ex = tonumber(d:match("embed_data|tilex|(%d+)") or d:match("embed_data|x|(%d+)"))
    local ey = tonumber(d:match("embed_data|tiley|(%d+)") or d:match("embed_data|y|(%d+)"))
    local sameTile = (ex == at.x and ey == at.y)
    local looksDisp = sameTile
        or name:lower():find("display", 1, true)
        or lowAll:find("display", 1, true)
        or d:find("|1422|", 1, true) or d:find("|2488|", 1, true) or d:find("|3794|", 1, true)
    if not looksDisp then return false end
    Gadgets.disp = nil
    if at.back then
        local back = at.back
        App.later(500, function() Shelf.back(back) end)
    end
    if d:find("add_item_picker", 1, true)
        or lowAll:find("currently empty", 1, true)
        or lowAll:find("is empty", 1, true)
        or lowAll:find("nothing on display", 1, true)
        or lowAll:find("put something", 1, true)
        or lowAll:find("select an item", 1, true)
        or lowAll:find("what would you like to display", 1, true) then
        return false
    end
    local body = "dialog_name|" .. name .. "\n"
    local hasEmbed = false
    for k, v in d:gmatch("embed_data|([^|\n]+)|([^|\n]*)") do
        body = body .. k .. "|" .. v .. "|\n"
        hasEmbed = true
    end
    if not hasEmbed then
        body = body .. "tilex|" .. at.x .. "|\ntiley|" .. at.y .. "|\n"
    end
    local function isTakeLabel(s)
        s = Social.plain(s or ""):lower()
        if s == "" then return false end
        if s:find("cancel") or s:find("close") or s:find("leave") or s:find("back") or s:find("put") or s:find("place") then
            return false
        end
        for _, w in ipairs({ "take", "remove", "retrieve", "pick", "collect", "withdraw", "grab", "get", "drop", "yes", "ok", "confirm" }) do
            if s:find(w, 1, true) then return true end
        end
        return false
    end
    local button
    for id, text in d:gmatch("add_button|([^|\n]+)|([^|\n]*)|") do
        if isTakeLabel(id .. " " .. text) then button = id; break end
    end
    if not button then
        for id, text in d:gmatch("add_button_with_icon|([^|\n]+)|([^|\n]*)|") do
            if isTakeLabel(id .. " " .. text) then button = id; break end
        end
    end
    if button then
        Tracker.reply(body .. "buttonClicked|" .. button .. "\n")
        Gadgets.collectDisplayDrop(at.x, at.y)
        return true
    end
    if isTakeLabel(acceptBtn) then
        Tracker.reply(body)
        Gadgets.collectDisplayDrop(at.x, at.y)
        return true
    end
    Tracker.write("General", "Display box dialog not auto-collected (" .. name .. "); toggle /surglog to inspect.")
    return false
end
function Gadgets.spawn(d)
    local now = Script.GetTime()
    if Gadgets.spawnSkip > 0 and now < Gadgets.spawnSkipUntil then
        Gadgets.spawnSkip = Gadgets.spawnSkip - 1
        return false
    end
    Gadgets.spawnSkip = 0
    if not Gadgets.zoom or not d:find("type|local", 1, true) then return false end
    local key = Gadgets.zoomKey or "mstate"
    local padded = "\n" .. d .. "\n"
    local modPadded, replaced = padded:gsub("\n" .. key .. "|0([|\n])", "\n" .. key .. "|1%1", 1)
    if replaced == 0 then return false end
    local mod = modPadded:sub(2, -2)
    Social.handleSpawn(d)
    Gadgets.spawnSkip = 1
    Gadgets.spawnSkipUntil = now + 4000
    App.later(80, function()
        local ok = pcall(SendVariantList, { [0] = "OnSpawn", [1] = mod }, -1, 0)
        if not ok then
            Gadgets.spawnSkip = 0
            Tracker.write("Errors", "Mod zoom: could not re-send the spawn")
        end
    end)
    return true
end
App.command("dispmove", "/dispmove", "Fast Display Box: allow hopping next to the box if it will not answer from where you stand (default off).", function()
    Shelf.hop = not Shelf.hop
    App.alert("Display box hop " .. (Shelf.hop and "`2on" or "`4off (stays in place)"))
end)
App.command("gemcount", "/gemcount", "Announce the gems on a tile when you punch it.", function()
    Gadgets.gemCount = not Gadgets.gemCount
    App.alert("Gem count " .. (Gadgets.gemCount and "`2on" or "`4off"))
end)
App.command("modzoom", "/modzoom [mstate|smstate]", "Unlimited unzoom (re-enter world after toggling).", function(a)
    a = Util.clip(a):lower()
    if a == "mstate" or a == "smstate" then
        Gadgets.zoomKey = a
        Gadgets.zoom = true
        App.alert("Mod zoom `2on`o (flag: " .. a .. "), re-enter the world")
        return
    end
    Gadgets.zoom = not Gadgets.zoom
    App.alert("Mod zoom " .. (Gadgets.zoom and "`2on" or "`4off") .. "`o (flag: " .. Gadgets.zoomKey .. "), re-enter the world")
end)
App.command("surglog", "/surglog", "Print dialogs to the console (for building auto surg / display debug).", function()
    Gadgets.surgLog = not Gadgets.surgLog
    App.alert("Dialog log " .. (Gadgets.surgLog and "`2on" or "`4off"))
end)
App.command("discord", "/discord", "Shift Proxy Discord.", function()
    App.alert("Join SHIFT PROXY: dc.gg/shift")
end)
PF = false
Walker = {
    flySpeed = 240, minTap = 3, doubleTap = false,
    job = nil, status = "idle", tapAt = 0, tapX = -1, tapY = -1,
    wps = {}, hazCache = {},
    HAZARD = { "spike", "lava", "death", "laser", "fire", "magma", "acid" },
}
function World.pfWorld()
    local ok, w = pcall(GetWorld)
    if ok and type(w) == "table" and (tonumber(w.width) or 0) > 0 then return math.floor(w.width), math.floor(w.height) end
end
Walker.world = World.pfWorld
function Walker.stop(quiet)
    local j = Walker.job
    Walker.job, Walker.status = nil, "idle"
    if not j then return end
    local cx, cy = World.tilePos()
    if cx and not quiet then pcall(FlyPath, cx, cy, 80) end
    if not quiet then App.print("Pathfinding stopped.") end
end
function Walker.busy() return Walker.job ~= nil end
function Walker.hazard(fg)
    local c = Walker.hazCache[fg]
    if c ~= nil then return c end
    local ok, info = pcall(GetItemInfo, fg)
    local name = (ok and type(info) == "table" and type(info.name) == "string") and info.name:lower() or ""
    c = false
    for _, w in ipairs(Walker.HAZARD) do if name:find(w, 1, true) then c = true; break end end
    Walker.hazCache[fg] = c
    return c
end
function Walker.open(x, y, W, H, cache)
    if x < 0 or y < 0 or x >= W or y >= H then return false end
    local key = y * W + x
    local v = cache[key]
    if v == nil then
        v = false
        local ok, t = pcall(GetTile, x, y)
        if ok and type(t) == "table" then
            local fg = tonumber(t.fg) or 0
            if fg == 0 then v = true
            elseif Walker.hazard(fg) then v = false
            elseif not t.collidable then v = true
            else
                local col = tonumber(t.coltype)
                if col == 2 or col == 0 or col == 6 then v = true end
            end
        end
        cache[key] = v
    end
    return v
end
function Walker.resolveGoal(gx, gy, W, H, cache)
    if Walker.open(gx, gy, W, H, cache) then return gx, gy end
    for r = 1, 4 do
        local best, bd
        for oy = -r, r do
            for ox = -r, r do
                if math.max(math.abs(ox), math.abs(oy)) == r and Walker.open(gx + ox, gy + oy, W, H, cache) then
                    local d = ox * ox + oy * oy + (oy > 0 and 1 or 0)
                    if not bd or d < bd then best, bd = { gx + ox, gy + oy }, d end
                end
            end
        end
        if best then return best[1], best[2] end
    end
end
function Walker.fail(j, msg)
    if Walker.job == j then Walker.job, Walker.status = nil, "idle" end
    App.print("`4Pathfind: " .. tostring(msg))
    return false
end
function Walker.done(j)
    if Walker.job == j then Walker.job, Walker.status = nil, "idle" end
    if j.announce then App.print("`2Arrived.") end
end
function Walker.issue(j)
    pcall(FlyPath, j.tx, j.ty, math.floor(j.speed))
end
function Walker.go(x, y, announce)
    x, y = math.floor(tonumber(x) or -1), math.floor(tonumber(y) or -1)
    if x < 0 or y < 0 then return false end
    local sx, sy = World.tilePos()
    local W, H = World.pfWorld()
    if not sx or not W then
        if announce then App.print("`4Pathfind: you are not in a world.") end
        return false
    end
    x, y = math.min(x, W - 1), math.min(y, H - 1)
    Walker.stop(true)
    local now = Script.GetTime()
    local j = { gx = x, gy = y, tx = x, ty = y, announce = announce, epoch = Arena.host.epoch or 0,
        startedAt = now, nextAt = 0, tries = 0, replans = 0, lastX = sx, lastY = sy, lastMoveAt = now,
        speed = Walker.flySpeed }
    Walker.job = j
    local gx, gy = Walker.resolveGoal(x, y, W, H, {})
    if not gx then return Walker.fail(j, "the target tile is blocked.") end
    j.tx, j.ty = gx, gy
    if announce then App.print("Flying to (" .. gx .. ", " .. gy .. ")") end
    if math.max(math.abs(sx - gx), math.abs(sy - gy)) <= 1 then Walker.done(j); return true end
    Walker.status = "flying"
    Walker.issue(j)
    return true
end
function Walker.tick(now)
    local j = Walker.job
    if not j or now < j.nextAt then return end
    j.nextAt = now + 100
    if (Arena.host.epoch or 0) ~= j.epoch then Walker.stop(true); return end
    local cx, cy = World.tilePos()
    if not cx then Walker.stop(true); return end
    if now - j.startedAt > 60000 then Walker.fail(j, "timed out."); return end
    local moved = math.max(math.abs(cx - j.lastX), math.abs(cy - j.lastY))
    if moved > 0 then j.lastMoveAt = now end
    j.lastX, j.lastY = cx, cy
    local dg = math.max(math.abs(cx - j.tx), math.abs(cy - j.ty))
    if dg <= 1 then Walker.done(j); return end
    if moved >= math.max(6, math.ceil(j.speed * 0.2 / 32) + 3) then
        j.replans = j.replans + 1
        if j.replans > 3 then Walker.fail(j, "the server keeps correcting your position."); return end
        j.speed = math.max(80, j.speed * 0.7)
        j.lastMoveAt = now
        Walker.issue(j)
        return
    end
    Walker.status = "flying, " .. dg .. " tiles left"
    if now - j.lastMoveAt > 1500 then
        if dg <= 3 then Walker.done(j); return end
        j.tries = j.tries + 1
        j.lastMoveAt = now
        if j.tries > 3 then Walker.fail(j, "the way is blocked.") else Walker.issue(j) end
    end
end
function Walker.statusText()
    local j = Walker.job
    if not j then return "idle" end
    return Walker.status .. " -> (" .. j.gx .. ", " .. j.gy .. ")"
end
function Walker.wpKey() return Arena.host.rawWorld() or "?" end
function Walker.wpList()
    local out = {}
    for name, p in pairs(Walker.wps[Walker.wpKey()] or {}) do out[#out + 1] = { name = name, x = p.x, y = p.y } end
    table.sort(out, function(a, b) return a.name < b.name end)
    return out
end
function Walker.wpSet(name, x, y)
    name = Util.clip(name):lower()
    if not name:match("^[%w_%-]+$") or #name > 16 then return false, "Use 1-16 letters, numbers, - or _." end
    if not x then x, y = World.tilePosAny() end
    if not x then return false, "You are not in a world." end
    local k = Walker.wpKey()
    Walker.wps[k] = Walker.wps[k] or {}
    Walker.wps[k][name] = { x = x, y = y }
    return true, "Waypoint '" .. name .. "' saved at (" .. x .. ", " .. y .. ")."
end
function Walker.wpDel(name)
    local t = Walker.wps[Walker.wpKey()]
    name = Util.clip(name):lower()
    if t and t[name] then t[name] = nil; return true end
    return false
end
function Walker.findPlayer(query)
    query = Util.clip(Social.plain(query)):lower()
    if query == "" then return nil end
    local me = Social.self()
    local myId = me and tonumber(me.netid)
    local ok, list = pcall(Client.GetPlayers)
    if not ok or type(list) ~= "table" then return nil end
    local best
    for _, p in ipairs(list) do
        if type(p) == "table" and p.pos and tonumber(p.netid) ~= myId then
            local nm = Util.displayName(p.name):lower()
            if nm == query then return p end
            if nm:find(query, 1, true) and not best then best = p end
        end
    end
    return best
end
function Walker.goNamed(name)
    local t = Walker.wps[Walker.wpKey()]
    local w = t and t[Util.clip(name):lower()]
    if w then return Walker.go(w.x, w.y, true) end
    local p = Walker.findPlayer(name)
    if p then return Walker.go(math.floor(p.pos.x / 32), math.floor(p.pos.y / 32), true) end
    App.print("`4No waypoint or player called '" .. Util.clip(name) .. "' here.")
    return false
end
App.command("path", "/path <x> <y | waypoint | player>", "Pathfind to a tile, a saved waypoint or a player.", function(a)
    a = Util.clip(a)
    local x, y = a:match("^(%d+)[%s,]+(%d+)$")
    if x then
        local tx, ty = tonumber(x), tonumber(y)
        App.later(0, function() Walker.go(tx, ty, true) end)
    elseif a ~= "" then
        App.later(0, function() Walker.goNamed(a) end)
    else
        App.print("Use /path <x> <y>, /path <waypoint> or /path <player>.")
    end
end)
App.command("goto", "/goto <player>", "Pathfind to a player in this world.", function(a)
    if Util.clip(a) == "" then App.print("Use /goto <player name>."); return end
    App.later(0, function() Walker.goNamed(a) end)
end)
App.command("wp", "/wp [set <name>|go <name>|del <name>|clear|list]", "Waypoints: save tiles in this world and pathfind back to them.", function(a)
    local cmd, rest = Util.clip(a):match("^(%S*)%s*(.*)$")
    cmd = (cmd or ""):lower()
    if cmd == "set" or cmd == "add" then
        local _, m = Walker.wpSet(rest); App.print(m)
    elseif cmd == "del" or cmd == "remove" then
        App.print(Walker.wpDel(rest) and "Waypoint removed." or "No such waypoint.")
    elseif cmd == "clear" then
        Walker.wps[Walker.wpKey()] = {}; App.print("Waypoints cleared for this world.")
    elseif cmd == "go" then
        App.later(0, function() Walker.goNamed(rest) end)
    elseif cmd == "" or cmd == "list" then
        local l = Walker.wpList()
        if #l == 0 then App.print("No waypoints here. Use /wp set <name>.") return end
        for _, w in ipairs(l) do App.print(w.name .. "  (" .. w.x .. ", " .. w.y .. ")") end
    else
        App.later(0, function() Walker.goNamed(Util.clip(a)) end)
    end
end)
App.command("pf", "/pf", "Toggle tap-to-pathfind (tap any far tile to travel there).", function()
    PF = not PF
    if not PF then Walker.stop(true) end
    App.print("Tap pathfind " .. (PF and "`2on" or "`4off"))
end)
App.command("pfstop", "/pfstop", "Stop active pathfinding.", function() Walker.stop(false) end)
App.command("pfspeed", "/pfspeed [80-1200]", "Set the FlyPath speed (px/s).", function(a)
    local n = tonumber(Util.clip(a):match("(%d+)"))
    if not n then
        App.print(("Fly speed: `2%d `wpx/s"):format(Walker.flySpeed))
        return
    end
    Walker.flySpeed = math.max(80, math.min(1200, n))
    App.print("Fly speed: " .. Walker.flySpeed .. " px/s")
end)
App.command("pfdouble", "/pfdouble", "Toggle: tap-pathfind needs a double tap (avoids accidental trips).", function()
    Walker.doubleTap = not Walker.doubleTap
    App.print("Double-tap pathfind " .. (Walker.doubleTap and "`2on" or "`4off"))
end)
function Gadgets.stopAll()
    local n = 0
    local function did(cond, fn) if cond then n = n + 1; pcall(fn) end end
    did(Walker.job ~= nil, function() Walker.stop(false) end)
    did(App.state.fish.enabled, function() App.state.fish.enabled = false end)
    did(App.state.mag.running, function() App.state.mag.running = false end)
    did(App.prefs.SpamEnabled, function() App.settings.set("SpamEnabled", false) end)
    did(App.state.sdb.running, function() App.state.sdb.running = false end)
    did(Gadgets.surg.on, function() Gadgets.surg.on = false end)
    did(App.state.cmdBusy, function() Arena.host.epoch = (Arena.host.epoch or 0) + 1; App.state.cmdBusy, App.state.cmdBusyAt = false, nil end)
    did(Shopper and Shopper.active, function() Shopper.stop() end)
    did(App.state.btk and App.state.btk.auto and App.state.btk.auto.on, function() Arena.host.autoStop("stopped by Stop All.") end)
    did(App.state.btk and App.state.btk.ch and App.state.btk.ch.active, function() Arena.chandStop("stopped by Stop All.") end)
    did(Social.puller.left > 0, Social.puller.stop)
    did(World.extra.rainbow or World.extra.collect, World.extra.stop)
    did(World.more.busy(), World.more.stop)
    did(World.autos.busy(), World.autos.stop)
    did(World.farm.busy(), World.farm.stop)
    pcall(Megaphone.stop)
    App.print(n > 0 and ("Stopped " .. n .. " running feature" .. (n == 1 and "" or "s") .. ".") or "Nothing was running.")
end
App.command("stopall", "/stopall", "Panic button: stop pathfinding, fishing, spam, broadcasts, surgery, scans and auto host.", function()
    Gadgets.stopAll()
    World.ptht.stop()
end)
App.command("magscan", "/magscan", "Scan every Magplant in the world and report the stock.", function() World.startMagScan() end)
function walkTap(kind, sx, sy)
    local types = Social.body.types
    if not types or kind ~= types.PointerDown then return end
    sx, sy = tonumber(sx), tonumber(sy)
    if not sx or not sy then return end
    local okw, wx, wy = pcall(Client.ScreenToWorld, sx, sy)
    if not okw or not tonumber(wx) or not tonumber(wy) then return end
    local x, y = math.floor(wx / 32), math.floor(wy / 32)
    if App.prefs.FastDisp and not (App.state.btk and App.state.btk.setup and App.state.btk.setup.active) then
        if Gadgets.grabTile(x, y) then return end
        local okt, t = pcall(GetTile, x, y)
        if okt and type(t) == "table" and Gadgets.isDisplay(t.fg) then
            Gadgets.openDisplay(x, y)
            return
        end
    end
    if not PF then return end
    local px, py = World.tilePosAny()
    if px and math.max(math.abs(x - px), math.abs(y - py)) < Walker.minTap then return end
    if Walker.doubleTap then
        local now = Script.GetTime()
        local again = now - Walker.tapAt < 450 and math.abs(x - Walker.tapX) <= 1 and math.abs(y - Walker.tapY) <= 1
        Walker.tapAt, Walker.tapX, Walker.tapY = now, x, y
        if not again then return end
        Walker.tapAt = 0
    end
    App.later(0, function() Walker.go(x, y, false) end)
end
Gadgets.surg = { on = false, done = 0, target = 100, netid = nil, last = 0 }
Gadgets.RULES = {
    { "fever is `3slowly rising", 4 }, { "fever is `6climbing", 4 }, { "command_7", 7 },
    { "Operation site: `6Unclean", 3 }, { "Operation site: `4Unsanitary", 3 }, { "Status: `4Awake", 2 },
    { "You can't see what you are doing", 0 }, { "becoming hard to see your work", 0 },
    { "losing blood `4very quickly", 6 }, { "losing blood `3slowly", 6 }, { "`6losing blood", 6 },
    { "command_1", 1 },
}
function Gadgets.operate()
    local u = Gadgets.surg
    if not u.on or not u.netid then return end
    for _, id in ipairs({ 1258, 1260, 1262, 1264, 1266, 1268, 1270 }) do
        if App.owned(id) < 20 then
            SendPacket(2, "action|buy\nitem|buy_surgkit")
            App.later(700, Gadgets.operate)
            u.buys = (u.buys or 0) + 1
            if u.buys > 15 then u.on = false App.alert("`4Surgery stopped: cannot stock tools") end
            return
        end
    end
    u.buys = 0
    Tracker.reply("dialog_name|popup\nnetID|" .. u.netid .. "|\nbuttonClicked|surgery\n")
end
function Gadgets.wrench(text)
    local netid = tostring(text):match("action|wrench\n|netid|(%d+)")
    if Gadgets.surg.on and netid then
        Gadgets.surg.netid = tonumber(netid)
        App.later(500, Gadgets.operate)
    end
end
function Gadgets.surgDialog(d)
    local u = Gadgets.surg
    if not u.on or not d:find("end_dialog|surgery|", 1, true) then return false end
    for _, r in ipairs(Gadgets.RULES) do
        local n = r[2]
        if d:find(r[1], 1, true) and d:find("command_" .. n, 1, true) then
            App.later(200, function() Tracker.reply("dialog_name|surgery\nbuttonClicked|command_" .. n .. "\n") end)
            return true
        end
    end
    return false
end
function Gadgets.surgBubble(text)
    local u = Gadgets.surg
    if not u.on or Script.GetTime() - u.last < 2000 then return end
    for _, mark in ipairs({ "Hey,", "The Growtopian Hippocratic", "After a", "The patient" }) do
        if text:find(mark, 1, true) then
            u.last = Script.GetTime()
            u.done = u.done + 1
            App.alert("`2Surgery " .. u.done .. "/" .. u.target)
            if u.done >= u.target then u.on = false else App.later(500, Gadgets.operate) end
            return
        end
    end
end
App.command("surg", "/surg [amount]", "Auto surgery: run it, then wrench the patient. Buys surgery kits with gems.", function(a)
    local u = Gadgets.surg
    local n = tonumber(a)
    u.on = n ~= nil or not u.on
    u.target, u.done, u.netid, u.buys = n or 100, 0, nil, 0
    App.alert(u.on and ("Auto surg `2on`o (" .. u.target .. "). Wrench the patient. Buys kits with gems.") or "Auto surg `4off")
end)
AHSetup = { active = false, step = 0, at = 0 }
AHSetup.STEPS = {
    { "hostWheel1", "punch HOST WHEEL 1" }, { "hostWheel2", "punch HOST WHEEL 2", true },
    { "hostWheel3", "punch HOST WHEEL 3", true }, { "hostWheel4", "punch HOST WHEEL 4", true },
    { "hostWheel5", "punch HOST WHEEL 5", true },
    { "playerWheel1", "punch PLAYER WHEEL 1" }, { "playerWheel2", "punch PLAYER WHEEL 2", true },
    { "displayBox", "punch DISPLAY BOX 1 (bets)" }, { "displayBox2", "punch DISPLAY BOX 2 (for 2R)", true },
    { "standSpot", "punch the tile YOU STAND on" }, { "pullSpot", "punch the tile to PULL players to" },
    { "dropSpot", "punch the tile you stand on to DROP winnings" },
    { "lamp1", "punch LAMP 1", true }, { "lamp2", "punch LAMP 2", true }, { "doorGate", "punch the GATE", true },
}
function AHSetup.text()
    local st = AHSetup.STEPS[AHSetup.step]
    if not AHSetup.active then return "Guided setup is off" end
    return "SETUP " .. AHSetup.step .. "/" .. #AHSetup.STEPS .. ": " .. st[2] .. (st[3] and " (Next to skip)" or "")
end
function AHSetup.advance()
    AHSetup.step = AHSetup.step + 1
    if AHSetup.step > #AHSetup.STEPS then
        AHSetup.active = false
        App.alert("Auto host setup done. Ready to host.")
    else App.alert(AHSetup.text()) end
end
function AHSetup.start()
    if not Positions then App.alert("`cThe auto host did not load."); return end
    if App.state.btk.setup.active or App.state.btk.auto.on then App.alert("`cStop the BTK/BJ setup or auto host first."); return end
    AHSetup.backup = {}
    for k, v in pairs(Positions) do AHSetup.backup[k] = v end
    AHSetup.active, AHSetup.step = true, 0
    App.alert("Auto host guided setup. Punches only select tiles, nothing breaks.")
    AHSetup.advance()
end
function AHSetup.next()
    if not AHSetup.active then App.alert("`cNo setup running. Press Guided setup first."); return end
    local st = AHSetup.STEPS[AHSetup.step]
    local pos = Positions[st[1]]
    if not st[3] and not (pos and pos.x ~= 0) then App.alert("`cThis step is needed: " .. st[2]); return end
    AHSetup.advance()
end
function AHSetup.cancel()
    if not AHSetup.active then return end
    AHSetup.active = false
    for k, v in pairs(AHSetup.backup) do Positions[k] = v end
    App.alert("Setup cancelled, old spots restored")
end
function AHSetup.punch(x, y)
    if not AHSetup.active then return end
    Positions[AHSetup.STEPS[AHSetup.step][1]] = { x = x, y = y }
    App.alert("Set at (" .. x .. ", " .. y .. ")")
    AHSetup.advance()
end
function App.outgoingRaw(packet)
    if AHSetup.active and type(packet) == "table" and packet.type == 3 then
        local x, y = tonumber(packet.px), tonumber(packet.py)
        if x and y and x >= 0 and y >= 0 then
            local now = Script.GetTime()
            if now - AHSetup.at >= 800 then
                AHSetup.at = now
                App.later(0, function() AHSetup.punch(x, y) end)
            end
            return true
        end
    end
    if type(packet) == "table" and packet.type == 0 and tonumber(packet.x) and tonumber(packet.y) and (tonumber(packet.x) > 0 or tonumber(packet.y) > 0) then
        App.state.lastPos = { x = math.floor(packet.x / 32), y = math.floor(packet.y / 32) }
    end
    if type(packet) == "table" and packet.type == 3 and App.state.btk and App.state.btk.setup and App.state.btk.setup.active then
        local x, y = tonumber(packet.px), tonumber(packet.py)
        if x and y and x >= 0 and y >= 0 then
            local st, now = App.state.btk.setup, Script.GetTime()
            if not (st.lastX == x and st.lastY == y and now - (st.lastAt or 0) < 800) then
                st.lastX, st.lastY, st.lastAt = x, y, now
                App.later(0, function() Arena.host.setupPunch(x, y) end)
            end
            return true
        end
    end
    if type(packet) == "table" and packet.type == 3 and packet.value == 18 then
        if Gadgets.punch(tonumber(packet.px), tonumber(packet.py)) then return true end
    end
    if type(packet) == "table" and packet.type == 3 and packet.value == 32 and App.prefs.FastDisp then
        local px, py = tonumber(packet.px), tonumber(packet.py)
        if px and py and px >= 0 and py >= 0 then
            local okt, t = pcall(GetTile, px, py)
            if okt and type(t) == "table" and Gadgets.isDisplay(t.fg) then
                local now = Script.GetTime()
                if Gadgets.disp and Gadgets.disp.x == px and Gadgets.disp.y == py and now - Gadgets.disp.at < 600 then
                    return true
                end
                Gadgets.disp = { x = px, y = py, at = now }
            end
        end
    end
    if type(packet) == "table" and App.prefs.AntiPickup and packet.type == 11 then return true end
    return false
end
function App.incoming(v)
    if type(v) ~= "table" then return false end
    local event, d = v[0], v[1]
    if (event == "OnConsoleMessage" or event == "OnTextOverlay") and type(d) == "string" then pcall(Ui.chat.onConsole, d) end
    if event == "OnDialogRequest" and type(d) == "string" then
        if Shopper.onDialog(d) then return true end
        if Gadgets.surgDialog(d) or Gadgets.dialog(d) then return true end
    end
    if event == "OnTalkBubble" and type(v[2]) == "string" then
        Gadgets.surgBubble(v[2])
        local netid, msg = v[1], v[2]
        App.later(0, function() Arena.host.onChat(netid, msg) end)
        World.lingo.heard(netid, msg)
    end
    if event == "OnSpawn" and type(d) == "string" and Gadgets.spawn(d) then return true end
    if event == "OnConsoleMessage" and type(d) == "string" then
        if App.filterMatches(d) then return true end
        Tracker.collect.onConsole(d)
        return false
    end
    if event == "OnTalkBubble" and type(v[2]) == "string" then
        local annotated = Arena.annotateSpin(v[2], v[1])
        if annotated then
            SendVariantList({ [0] = "OnTalkBubble", [1] = v[1], [2] = annotated, [3] = v[3] or 0 })
            return true
        end
        return false
    end
    if event == "OnSpawn" and type(d) == "string" then Social.handleSpawn(d); return false end
    if event ~= "OnDialogRequest" or type(d) ~= "string" then return false end
    if (App.prefs.FastDrop or App.prefs.FastTrash) and Tracker.fastDialog(d) then return true end
    if d:find("in the Bank", 1, true) then Arena.host.bankSync(d) end
    if d:find("'s Inventory", 1, true) and Social.auto.onInventory(d) then return true end
    if App.state.smodal and d:find("'s Inventory", 1, true) then
        Panel.overlay(Tracker.inventoryBalance(d))
        return true
    end
    if App.state.mag.running and (d:find("MAGPLANT", 1, true) or d:find("Item Finder", 1, true)) then
        if d:find("MAGPLANT", 1, true) then Tracker.handleMagDialog(d) end
        return true
    end
    if Bank.phone.autoRunning() or App.prefs.TeleMode > 0 or App.state.btk.busy or App.state.cvBusy then
        for _, frag in ipairs(Bank.phone.RESULT_DIALOGS) do if d:find(frag, 1, true) then return true end end
    end
    if App.prefs.TeleMode > 0 and Bank.phone.action() and (d:find("Phone #", 1, true) or d:find("end_dialog|telephone", 1, true)
        or d:find("dialog_name|telephone", 1, true)) then
        local x, y = d:match("embed_data|x|(%d+)"), d:match("embed_data|y|(%d+)")
        if x and y then Bank.phone.ret(x, y, Bank.phone.action()) end
        return true
    end
    if App.prefs.DonateMode and (d:find("gifts waiting", 1, true) or d:find("How many to put in the box", 1, true)
        or d:find("The box is currently empty", 1, true)) then
        local x, y = d:match("embed_data|x|(%d+)"), d:match("embed_data|y|(%d+)")
        if x and y then
            App.state.donateX, App.state.donateY = tonumber(x), tonumber(y)
            App.alert(string.format("Donation Box set to (%s, %s)", x, y))
        end
        return true
    end
    return false
end
function App.tank(packet)
    World.farm.signal(packet)
    if App.state.fish.enabled and type(packet) == "table" and packet.type == 17 then App.state.fish.bite = true end
    return false
end
Panel.windowId = "shift_win"
Panel.tabs = { "Welcome", "Commands", "General", "Wrench", "Donate", "Trade", "Telephone", "Text & Skin",
    "Calculator", "Item DB", "Auto Fish", "Auto Pull", "AFK", "Magplant", "BTK/BJ", "Auto Host", "Casino", "Auto Spam", "Broadcast", "World", "Logs", "Settings", "Info" }
Panel.widgets = { bySection = {}, handlers = {}, seq = 0 }
function Panel.ctl(section, kind, props, onEvent)
    Panel.widgets.seq = Panel.widgets.seq + 1
    local id = "c" .. Panel.widgets.seq
    props.parent = Panel.windowId
    props.visible = (section == App.state.section)
    UI.Create(kind, id, props)
    Panel.widgets.bySection[section] = Panel.widgets.bySection[section] or {}
    table.insert(Panel.widgets.bySection[section], id)
    if onEvent then Panel.widgets.handlers[id] = onEvent end
    return id
end
function Panel.label(section, text)  return Panel.ctl(section, "text", { text = text }) end
function Panel.rule(section)         return Panel.ctl(section, "separator", {}) end
function Panel.button(section, text, fn, width)
    return Panel.ctl(section, "button", { text = text, width = width or 220 }, function(event) if event == "click" then fn() end end)
end
function Panel.checkbox(section, text, getter, setter)
    return Panel.ctl(section, "checkbox", { text = text, value = getter() }, function(event, value)
        if event == "change" then setter(tonumber(value) == 1 or value == true) end
    end)
end
function Panel.combo(section, text, items, getter, setter)
    return Panel.ctl(section, "combo", { text = text, items = table.concat(items, "|"), value = getter() },
        function(event, value) if event == "change" then setter(math.floor(tonumber(value) or 1)) end end)
end
function Panel.input(section, text, value, setter)
    return Panel.ctl(section, "input", { text = text, value = tostring(value) },
        function(event, value2) if event == "change" then setter(tostring(value2 or "")) end end)
end
Panel.dynamic = {}
function Panel.live(section, fn)
    local id = Panel.ctl(section, "text", { text = fn() })
    Panel.dynamic[id] = { section = section, fn = fn }
    return id
end
function Panel.setSection(name)
    App.state.section = name
    for sec, ids in pairs(Panel.widgets.bySection) do
        for _, id in ipairs(ids) do UI.Set(id, { visible = (sec == name) }) end
    end
end
Arena.showWindow = function(visible)
    App.settings.set("ShowWindow", visible)
    UI.Set(Panel.windowId, { visible = visible })
end
function Tracker.logText(category, count)
    local lines = {}
    for i, e in ipairs(Tracker.LOGS[category]) do
        if i > count then break end
        lines[#lines + 1] = "[" .. e.at .. "] " .. e.msg .. (e.count > 1 and (" (x" .. e.count .. ")") or "")
    end
    return #lines > 0 and table.concat(lines, "\n") or "(empty)"
end
Tracker.logCategory = "General"
function App.listen(event, name, fn)
    Script.Off(event, name)
    Script.On(event, name, fn)
    App.state.hooks[#App.state.hooks + 1] = { event = event, name = name }
end
function Panel.buildUI()
    UI.Window(Panel.windowId, { title = "SHIFT PROXY  |  " .. App.info.edition, x = 20, y = 70, width = 520, height = 470 })
    UI.Create("combo", "shift_nav", { parent = Panel.windowId, text = "Section", items = table.concat(Panel.tabs, "|"), value = 1 })
    UI.Create("separator", "shift_nav_rule", { parent = Panel.windowId })
    local function ah(text, cmd)
        Panel.button("Auto Host", text, function()
            if HostThread then HostThread(function() AHCommand(2, "action|input\n|text|" .. cmd) end) end
        end)
    end
    Panel.label("Auto Host", "Auto host controls")
    Panel.input("Auto Host", "Chat prefix (like ! . #)", "!", function(v)
        if not Config or #v < 1 or #v > 3 or v:find("[%w%s/`|]") then return end
        for _, k in ipairs({ "TriggerReme", "TriggerQeme", "TriggerLeme", "Trigger2R", "Trigger1R", "TriggerExit" }) do
            Config[k] = v .. (Config[k] or ""):gsub("^%p+", "")
        end
    end)
    ah("Open host menu", "/ahmenu"); ah("Command list", "/commands")
    ah("Stop game", "/stop"); ah("Pause game", "/hold"); ah("Resume game", "/continue"); ah("Open / close gate", "/gate")
    Panel.input("Auto Host", "Min bet (e.g. 1 bgl)", "1", function(v)
        local n = ParseBet and ParseBet(v); if Config and n and n >= 1 then Config.MinBet = math.floor(n) end
    end)
    Panel.input("Auto Host", "Max bet (e.g. 60 bgl, 0 = none)", "0", function(v)
        local n = ParseBet and ParseBet(v); if Config and n and n >= 0 then Config.MaxBet = math.floor(n) end
    end)
    Panel.rule("Auto Host")
    Panel.button("Auto Host", "AUTO HOST GUIDED SETUP", function() AHSetup.start() end, 240)
    Panel.button("Auto Host", "Setup: next / skip", function() AHSetup.next() end, 240)
    Panel.button("Auto Host", "Setup: cancel", function() AHSetup.cancel() end, 240)
    Panel.live("Auto Host", function() return AHSetup.text() end)
    Panel.rule("Auto Host")
    Panel.label("Auto Host", "Set spots: stand on the tile, then press")
    for _, v in ipairs({ { "Host wheel 1", "/wheel1" }, { "Host wheel 2", "/wheel2" }, { "Host wheel 3", "/wheel3" }, { "Host wheel 4", "/wheel4" }, { "Host wheel 5", "/wheel5" }, { "Player wheel 1", "/pwheel1" },
        { "Player wheel 2", "/pwheel2" }, { "Display box 1", "/displaybox" }, { "Display box 2", "/displaybox2" },
        { "Stand spot", "/standspot" }, { "Pull spot", "/pullspot" }, { "Drop spot", "/dropspot" },
        { "Lamp 1", "/lamp1" }, { "Lamp 2", "/lamp2" }, { "Gate", "/dgate" } }) do ah("Set " .. v[1], v[2]) end
    Panel.label("Welcome", "SHIFT PROXY - " .. App.info.edition .. "  v" .. App.info.version)
    Panel.label("Welcome", "A clean, local-only toolkit for Creative Growtopia.")
    Panel.rule("Welcome")
    Panel.live("Welcome", function() return "Authorization: " .. App.state.authStatus end)
    Panel.label("Welcome", "API: " .. App.info.api)
    Panel.live("Welcome", function() return "Uptime: " .. Util.span(Script.GetTime() - App.state.startedAt) end)
    Panel.rule("Welcome")
    Panel.label("Welcome", "Use the Section list above to open General, Wrench, Donate, Trade, Telephone, Text & Skin, Calculator, Item DB, Auto Fish, Auto Pull, AFK, Magplant, World, Logs, Settings and Info.")
    Panel.label("Welcome", "Chat: /shift opens the menu, /imgui shows or hides this panel, /shifthelp lists commands.")
    Panel.label("Commands", "Run a command here (works even if chat commands are not reaching the script):")
    Panel.input("Commands", "Command (e.g. /shifthelp)", "", function(v) App.state.cmdText = v end)
    Panel.button("Commands", "Run", function()
        local t = Util.clip(App.state.cmdText or "")
        if t == "" then App.alert("`4Type a command first."); return end
        if not App.execute(t) then App.alert("`4Unknown command: " .. t) end
    end, 120)
    Panel.live("Commands", function() return "Chat messages seen by the hook: " .. tostring(App.state.chatSeen or 0)
        .. ((App.state.chatSeen or 0) == 0 and "  (0 = the game is not passing chat to scripts; use the box above)" or "") end)
    Panel.label("Commands", "Chat commands (type in the chat box):")
    local lines = {}
    for _, c in ipairs(App.commandList) do
        if not (c.name:find("^btk") or c.name:find("^bj")) then lines[#lines + 1] = c.usage .. "  -  " .. c.desc end
    end
    for i = 1, #lines, 18 do Panel.label("Commands", table.concat(lines, "\n", i, math.min(i + 17, #lines))) end
    Panel.label("General", "General toggles (documented client features only)")
    Panel.rule("General")
    for _, t in ipairs(App.GENERAL) do
        Panel.checkbox("General", t.label, function() return App.prefs[t.key] end, function(v) App.setToggle(t.key, v) end)
    end
    Panel.input("General", "Filter keywords (comma separated)", App.prefs.FilterKeywords, function(v) App.settings.set("FilterKeywords", v) end)
    Panel.label("General", "The filter hides console messages containing any keyword (for example: sb, spam).")
    Panel.rule("General")
    Panel.live("General", Tracker.balanceSummary)
    Panel.checkbox("General", "On-Tile Gem Numbers (ID 112)", function() return App.prefs.GemTileOverlay end, function(v) App.settings.set("GemTileOverlay", v) end)
    Panel.checkbox("General", "Click to take locks and Display Box items", function() return App.prefs.FastDisp end, function(v) App.settings.set("FastDisp", v) end)
    Panel.checkbox("General", "Mod Zoom (re-enter world)", function() return Gadgets.zoom end, function(v) Gadgets.zoom = v end)
    Panel.label("Wrench", "Wrench mode: click a player with the wrench to run the action.")
    Panel.combo("Wrench", "Mode", Social.WRENCH_LABELS, function() return App.prefs.WrenchMode + 1 end, function(i) App.settings.set("WrenchMode", i - 1) end)
    Panel.input("Wrench", "Pull text ({GrowID})", App.prefs.WrenchPullText, function(v) App.settings.set("WrenchPullText", v) end)
    Panel.input("Wrench", "Kick text ({GrowID})", App.prefs.WrenchKickText, function(v) App.settings.set("WrenchKickText", v) end)
    Panel.input("Wrench", "Ban text ({GrowID})", App.prefs.WrenchBanText, function(v) App.settings.set("WrenchBanText", v) end)
    Panel.live("Wrench", function() return "Trade target: " .. App.state.tradeTarget end)
    Panel.checkbox("Wrench", "Body Wrench (touch a player's body)", function() return App.prefs.BodyWrench end, function(v) App.settings.set("BodyWrench", v) end)
    Panel.label("Wrench", "With the Wrench selected, touching a player counts as a wrench click. Never targets you.")
    Panel.label("Donate", "Wrench a Donation Box with Donate Mode on to select it.")
    Panel.checkbox("Donate", "Donate Mode", function() return App.prefs.DonateMode end, function(v)
        App.settings.set("DonateMode", v); if not v then App.state.donateX, App.state.donateY = 0, 0 end end)
    Panel.input("Donate", "Amount", App.prefs.DonateAmount, function(v) App.settings.set("DonateAmount", v) end)
    for _, l in ipairs(Bank.locks) do Panel.button("Donate", "Donate " .. l.label, function() Bank.donate(l, App.prefs.DonateAmount) end) end
    Panel.button("Donate", "Donate all locks", Bank.donateAll)
    Panel.button("Donate", "Take everything from box", Bank.takeAllDonations)
    Panel.live("Donate", function()
        return App.state.donateX == 0 and "Donation Box: not selected" or string.format("Donation Box: (%d, %d)", App.state.donateX, App.state.donateY) end)
    Panel.label("Trade", "Add locks to the open trade window.")
    Panel.input("Trade", "Amount", App.prefs.TradeAmount, function(v) App.settings.set("TradeAmount", v) end)
    for _, l in ipairs(Bank.locks) do Panel.button("Trade", "Add " .. l.label, function() Bank.tradeAdd(l, App.prefs.TradeAmount) end) end
    Panel.button("Trade", "Add all locks", Bank.tradeAll)
    Panel.button("Trade", "Clear trade locks", Bank.tradeClear)
    Panel.label("Telephone", "Automatically answer a Telephone dialog.")
    Panel.combo("Telephone", "Action", Panel.TELE_LABELS, function() return App.prefs.TeleMode + 1 end, function(i) Bank.phone.set(i - 1) end)
    Panel.checkbox("Telephone", "Auto CV all locks (/autocv)", function() return App.prefs.AutoCVLocks end, function(v) App.settings.set("AutoCVLocks", v) end)
    Panel.label("Telephone", "Converts 100 WL / DL / BGL right after you collect them (DL needs a Telephone within 3 tiles).")
    Panel.button("Telephone", "Find nearby Telephone", function() App.commands.telefind() end)
    Panel.label("Text & Skin", "Chat decoration")
    Panel.combo("Text & Skin", "Text color", Social.COLOR_NAMES, function() return App.prefs.ColorIdx end, function(i) App.settings.set("ColorIdx", i) end)
    Panel.rule("Text & Skin")
    Panel.label("Text & Skin", "Skin color presets")
    for _, p in ipairs(Social.SKIN_PRESETS) do Panel.button("Text & Skin", p[1], function() Social.setSkin(p[2], p[3], p[4]) end, 140) end
    Panel.label("Calculator", "Supports + - * / % and parentheses.")
    local calcBox = Panel.input("Calculator", "Expression", "", function() end)
    Panel.button("Calculator", "Calculate", function()
        local c = UI.Get(calcBox); Util.runCalc(c and c.value or "") end)
    Panel.button("Calculator", "Clear history", function() App.state.calcResult = "Waiting for input..."; App.state.calcHistory = {} end)
    Panel.live("Calculator", function() return "Result: " .. App.state.calcResult end)
    Panel.live("Calculator", function() return #App.state.calcHistory > 0 and ("History:\n" .. table.concat(App.state.calcHistory, "\n")) or "History: (empty)" end)
    Panel.label("Item DB", "Search by item name or ID.")
    local itemBox = Panel.input("Item DB", "Search", "", function() end)
    Panel.button("Item DB", "Search", function() local c = UI.Get(itemBox); Tracker.searchItems(c and c.value or "") end)
    Panel.live("Item DB", function() return App.state.itemResults end)
    Panel.label("Auto Fish", "Experimental. Stand beside water with a rod equipped.")
    Panel.combo("Auto Fish", "Cast direction", { "Right", "Left" }, function() return App.prefs.FishDir end, function(i) App.settings.set("FishDir", i) end)
    Panel.input("Auto Fish", "Bait item ID", App.prefs.FishBait, function(v) App.settings.set("FishBait", v) end)
    Panel.button("Auto Fish", "Start / Stop", function()
        App.state.fish.enabled = not App.state.fish.enabled; App.state.fish.state = "idle"
        App.alert("Auto Fish " .. (App.state.fish.enabled and "`2started" or "`4stopped")) end)
    Panel.button("Auto Fish", "Reset stats", function() App.state.fish.cast, App.state.fish.caught = 0, 0 end)
    Panel.live("Auto Fish", function()
        return string.format("Status: %s   Casts: %d   Catches: %d", App.state.fish.enabled and App.state.fish.state or "stopped", App.state.fish.cast, App.state.fish.caught) end)
    Panel.label("Auto Pull", "Pull players who spawn on a saved tile (up to 5 slots).")
    Panel.checkbox("Auto Pull", "Auto Pull", function() return App.prefs.AutoPull end, function(v) App.settings.set("AutoPull", v) end)
    Panel.button("Auto Pull", "Save my tile in the next free slot", function() App.commands.posautopull("") end)
    Panel.button("Auto Pull", "Clear all slots", function() App.commands.clearposautopull("") end)
    Panel.input("Auto Pull", "Minimum balance (50dl, 2bgl, off)", Social.auto.fmtMin(), function(v) Social.auto.ui = Social.auto.ui or {}; Social.auto.ui.min = v end)
    Panel.button("Auto Pull", "Set minimum balance", function() App.commands.pullmin((Social.auto.ui and Social.auto.ui.min) or "") end)
    Panel.checkbox("Auto Pull", "Pull if the balance can't be read", function() return App.prefs.PullUnknown end, function(v) App.settings.set("PullUnknown", v) end)
    Panel.input("Auto Pull", "Blacklist: player name or user ID", "", function(v) Social.auto.ui = Social.auto.ui or {}; Social.auto.ui.name = v end)
    Panel.button("Auto Pull", "Add to blacklist", function() App.commands.apbladd((Social.auto.ui and Social.auto.ui.name) or "") end)
    Panel.button("Auto Pull", "Remove from blacklist", function() App.commands.apblremove((Social.auto.ui and Social.auto.ui.name) or "") end)
    Panel.live("Auto Pull", function()
        local rows = {}
        for i = 1, 5 do
            local x, y = App.prefs["Pull" .. i .. "X"], App.prefs["Pull" .. i .. "Y"]
            rows[#rows + 1] = string.format("Slot %d: %s", i, x > 0 and string.format("(%d, %d)", x, y) or "empty")
        end
        return table.concat(rows, "\n") end)
    Panel.label("AFK", "Sends your own message when you go AFK / come back.")
    Panel.input("AFK", "AFK message", App.prefs.AfkMessage, function(v) App.settings.set("AfkMessage", v) end)
    Panel.input("AFK", "Back message", App.prefs.AfkBackMessage, function(v) App.settings.set("AfkBackMessage", v) end)
    Panel.button("AFK", "Toggle AFK", function() World.setAfk(App.state.afkSince == 0) end)
    Panel.checkbox("AFK", "Anti-disconnect while AFK", function() return App.prefs.AfkAntiDC end, function(v) App.settings.set("AfkAntiDC", v) end)
    Panel.checkbox("AFK", "Anti-disconnect always on (/antidc)", function() return App.prefs.AntiDC end, function(v) App.settings.set("AntiDC", v) end)
    Panel.combo("AFK", "Anti-DC method", { "Turn in place", "Step side to side" }, function() return App.prefs.AntiDCMode end, function(i) App.settings.set("AntiDCMode", i) end)
    Panel.combo("AFK", "Anti-DC every", { "10 s", "20 s", "30 s", "45 s", "60 s", "90 s", "120 s" },
        function() local v = { 10, 20, 30, 45, 60, 90, 120 }; for i, n in ipairs(v) do if n >= App.prefs.AntiDCInterval then return i end end return 3 end,
        function(i) App.settings.set("AntiDCInterval", ({ 10, 20, 30, 45, 60, 90, 120 })[i]) end)
    Panel.live("AFK", function() return (World.antiDcActive() and "Anti-DC: ON   " or "Anti-DC: off   ") .. (App.state.afkSince == 0 and "Status: active" or ("Status: AFK for " .. Util.span(Script.GetTime() - App.state.afkSince))) end)
    Panel.label("BTK/BJ", "All-World BTK / BJ (Backpack Chandeliers, NO Magplant). Guided Setup saves per world.")
    Panel.button("BTK/BJ", "GUIDED SETUP (punch tiles)", function() Arena.host.setupStart() end, 240)
    Panel.button("BTK/BJ", "Next / skip", function() Arena.host.setupNext() end, 115)
    Panel.button("BTK/BJ", "Cancel setup", function() Arena.host.setupCancel() end, 115)
    Panel.button("BTK/BJ", "Export world layout", function() Arena.host.exportWorld() end, 180)
    Panel.live("BTK/BJ", function()
        return Arena.host.setupText()
            .. "\nCenter: (" .. App.prefs.BTKCenterX .. "," .. App.prefs.BTKCenterY .. ")  Pull P1: (" .. App.prefs.BTKSpot1X .. "," .. App.prefs.BTKSpot1Y .. ")  P2: (" .. App.prefs.BTKSpot2X .. "," .. App.prefs.BTKSpot2Y .. ")"
            .. "\nBet P1: " .. Arena.btkListText("BTKBet1List") .. "   Bet P2: " .. Arena.btkListText("BTKBet2List")
            .. "\nBreak P1: " .. Arena.btkListText("BTKBreak1List") .. "   Break P2: " .. Arena.btkListText("BTKBreak2List")
            .. "\nTax: " .. Arena.btkListText("BTKTaxList")
    end)
    Panel.rule("BTK/BJ")
    Panel.combo("BTK/BJ", "Mode", { "BTK", "BJ (Stop & Go)" }, function() return App.prefs.BTKMode end, function(i)
        if App.state.btk.auto.on or App.state.btk.busy then App.alert("`cStop auto host before switching mode.")
        else App.settings.set("BTKMode", i); App.state.btk.m = nil; App.alert("Enabled " .. (i == 2 and "BJ" or "BTK") .. " Mode") end
    end)
    Panel.combo("BTK/BJ", "Chandelier tiles (1 or 3)", { "1 tile (BTK places 3x)", "3 tiles (BTK places 1x each)" },
        function() return App.prefs.BTKChandTiles == 1 and 1 or 2 end,
        function(i)
            if App.state.btk.auto.on or App.state.btk.busy then App.alert("`cStop auto host before changing tile count.")
            else App.settings.set("BTKChandTiles", i == 1 and 1 or 3); App.alert("Chandelier tiles set to " .. App.prefs.BTKChandTiles) end
        end)
    Panel.combo("BTK/BJ", "Tax percent", { "0%", "1%", "2%", "3%", "4%", "5%", "6%", "7%", "8%", "9%", "10%" },
        function() return math.min(App.prefs.BTKTaxPct, 10) + 1 end, function(i) App.settings.set("BTKTaxPct", i - 1) end)
    Panel.combo("BTK/BJ", "Tax drop share", { "0%", "25%", "50%", "75%", "100%" },
        function() return math.floor(App.prefs.BTKTaxShare / 25) + 1 end, function(i) App.settings.set("BTKTaxShare", (i - 1) * 25) end)
    Panel.combo("BTK/BJ", "Break timeout", { "60s", "90s", "120s", "180s", "300s", "600s" },
        function() local v = { 60, 90, 120, 180, 300, 600 }; for i, n in ipairs(v) do if n >= App.prefs.BTKAutoTimeout then return i end end return 2 end,
        function(i) App.settings.set("BTKAutoTimeout", ({ 60, 90, 120, 180, 300, 600 })[i]) end)
    Panel.input("BTK/BJ", "Join word (Full Auto)", App.prefs.BTKJoinWord, function(v) if Util.clip(v) ~= "" then App.settings.set("BTKJoinWord", Util.clip(v)) end end)
    Panel.input("BTK/BJ", "BJ stop/go wait (s)", App.prefs.BTKStopWait, function(v) if tonumber(v) then App.settings.set("BTKStopWait", v) end end)
    Panel.input("BTK/BJ", "Telephone # (DL->BGL)", App.prefs.BTKPhone, function(v) if tonumber(v) then App.settings.set("BTKPhone", v) end end)
    Panel.checkbox("BTK/BJ", "Gem Pop (chat/bubble)", function() return App.prefs.GemPop end, function(v) App.settings.set("GemPop", v); Gems.last, Gems.announced, Gems.changedAt = {}, {}, {} end)
    Panel.rule("BTK/BJ")
    Panel.button("BTK/BJ", "Start / stop AUTO HOST (no pull)", function() if App.state.btk.auto.on then Arena.host.autoStop() else Arena.host.autoStart(false) end end, 260)
    Panel.button("BTK/BJ", "Start / stop FULL AUTO (pulls)", function() if App.state.btk.auto.on then Arena.host.autoStop() else Arena.host.autoStart(true) end end, 260)
    Panel.button("BTK/BJ", "Free both seats", function() App.commands.btkkick("") end, 160)
    Panel.button("BTK/BJ", "Take bets", function() Arena.host.take() end, 150)
    Panel.button("BTK/BJ", "Chandeliers / Next", function() App.commands.btkchand("") end, 160)
    Panel.button("BTK/BJ", "BJ: GO (break)", function() Arena.host.bjGo() end, 150)
    Panel.button("BTK/BJ", "BJ: STOP (stand)", function() Arena.host.bjStop() end, 150)
    Panel.button("BTK/BJ", "Check gems", function() Arena.host.check() end, 150)
    Panel.button("BTK/BJ", "Drop prize & reset", function() Arena.host.drop() end, 160)
    Panel.button("BTK/BJ", "Reset round", function() Arena.host.resetRound() end, 150)
    Panel.button("BTK/BJ", "Buy 250 Chands (SHOPY)", function() Shopper.start() end, 200)
    Panel.live("BTK/BJ", function()
        local a, b = App.state.btk.auto, App.state.btk
        return string.format("%s\nAuto: %s | Prize: %s | Winner: %s%s\nChands: %s",
            Arena.host.bjStatusText(),
            a.on and ("RUNNING (" .. a.phase .. ")") or "off",
            Arena.host.fmt(b.prize or 0), tostring(b.winner or "-"), b.busy and " (working...)" or "",
            Arena.chandText())
    end)
    Panel.label("Magplant", "Counts the stock of every Magplant in the current world.")
    Panel.button("Magplant", "Scan world", World.startMagScan)
    Panel.button("Magplant", "Stop scan", function() App.state.mag.running = false end)
    Panel.live("Magplant", function() return "Progress: " .. App.state.mag.progress end)
    Panel.live("Magplant", function() return App.state.mag.report end)
    Panel.label("Casino", "Spin reader: labels 'spun the wheel' results and flags typed (fake) spins. Display only.")
    Panel.combo("Casino", "Mode", Arena.modes, function() return App.prefs.CasinoMode + 1 end, function(i) App.settings.set("CasinoMode", i - 1) end)
    Panel.checkbox("Casino", "Long spin (all readers in the bubble)", function() return App.prefs.CasinoLong end, function(v) App.settings.set("CasinoLong", v) end)
    Panel.combo("Casino", "Short spin layout (/sspin)", { "Result (spin)", "(spin) Result" }, function() return App.prefs.CasinoFormat end, function(i) App.settings.set("CasinoFormat", i) end)
    Panel.checkbox("Casino", "Echo spins to console", function() return App.prefs.CasinoEcho end, function(v) App.settings.set("CasinoEcho", v) end)
    Panel.live("Casino", function() return Social.plain(Arena.casinoStats()) .. "\n" .. Social.plain(Arena.casinoLast()) end)
    Panel.combo("Casino", "Lewa multiplier", { "x5", "x6", "x7", "x8" }, function() return App.prefs.CasinoLewaMulti - 4 end, function(i) App.settings.set("CasinoLewaMulti", i + 4) end)
    Panel.live("Casino", function() return "Recent spins:\n" .. Tracker.logText("Casino", 8) end)
    Panel.label("Casino", "Host tools are in the BTK/BJ section.")
    Panel.label("Auto Spam", "Sends your own messages in turn. Minimum interval 2 seconds.")
    Panel.checkbox("Auto Spam", "Auto-Spam", function() return App.prefs.SpamEnabled end, function(v) Social.setSpam(v) end)
    Panel.input("Auto Spam", "Interval (ms)", App.prefs.SpamInterval, function(v) App.settings.set("SpamInterval", v) end)
    local spamBox = Panel.input("Auto Spam", "New message", "", function() end)
    Panel.button("Auto Spam", "Add message", function()
        local c = UI.Get(spamBox); local t = Util.clip(tostring(c and c.value or ""):gsub("|", " "))
        if t ~= "" then local l = Social.spamList(); l[#l + 1] = t; Social.setSpamList(l) end end)
    Panel.button("Auto Spam", "Remove last message", function() local l = Social.spamList(); table.remove(l); Social.setSpamList(l) end)
    Panel.button("Auto Spam", "Clear all messages", function() Social.setSpamList({}) end)
    Panel.live("Auto Spam", function()
        local l = Social.spamList(); local rows = {}
        for i, t in ipairs(l) do rows[#rows + 1] = i .. ". " .. t end
        return #rows > 0 and table.concat(rows, "\n") or "No messages yet." end)
    Panel.label("Broadcast", "Super Broadcast (SB)")
    Panel.button("Broadcast", "Open Auto SB", function() Megaphone.open() end, 105)
    Panel.rule("Broadcast")
    Panel.label("Broadcast", "Super Duper Broadcast (SDB, needs a Megaphone)")
    Panel.input("Broadcast", "SDB line 1", App.prefs.SDBLine1, function(v) App.settings.set("SDBLine1", v) end)
    Panel.input("Broadcast", "SDB line 2", App.prefs.SDBLine2, function(v) App.settings.set("SDBLine2", v) end)
    Panel.input("Broadcast", "SDB line 3", App.prefs.SDBLine3, function(v) App.settings.set("SDBLine3", v) end)
    Panel.input("Broadcast", "SDB amount", App.prefs.SDBMax, function(v) App.settings.set("SDBMax", v) end)
    Panel.input("Broadcast", "Extra timer (minutes)", App.prefs.SDBExtraTimer, function(v) App.settings.set("SDBExtraTimer", v) end)
    Panel.button("Broadcast", "Start SDB", function() Social.startSDB(false) end, 105)
    Panel.button("Broadcast", "Stop SDB", Social.stopSDB, 105)
    Panel.button("Broadcast", "Reset SDB", Social.resetSDB, 105)
    Panel.live("Broadcast", function() return string.format("SDB: %s  %d / %d", App.state.sdb.running and "running" or "idle", App.state.sdb.count, App.prefs.SDBMax) end)
    Panel.live("World", function()
        local ok, w = pcall(GetWorld)
        if not ok or type(w) ~= "table" or (w.name or "") == "" then return "Not in a world." end
        local out = { "World: " .. tostring(w.name),
            string.format("Size: %s x %s  (%s tiles, %s objects)", tostring(w.width), tostring(w.height),
                tostring(w.tilecount), tostring(w.objectcount)) }
        local okp, players = pcall(Client.GetPlayers)
        if okp and type(players) == "table" then
            out[#out + 1] = "Players (" .. #players .. "):"
            for i, p in ipairs(players) do
                if i > 12 then out[#out + 1] = "..."; break end
                out[#out + 1] = string.format("  %s  (net %s)", Util.displayName(p.name), tostring(p.netid))
            end
        end
        local oko, objs = pcall(Client.GetObjects)
        if oko and type(objs) == "table" then out[#out + 1] = "Dropped objects: " .. #objs end
        return table.concat(out, "\n") end)
    Panel.live("Logs", function() return Social.plain(Tracker.ledgerSummary()) end)
    Panel.live("Logs", function()
        local out = {}
        for _, line in ipairs(Tracker.ledgerLines("", "")) do if line:sub(1, 2) == "  " then out[#out + 1] = Social.plain(line) end end
        return #out > 0 and table.concat(out, "\n") or "No drops or collections yet."
    end)
    Panel.combo("Logs", "Category", Tracker.LOG_ORDER, function() for i, c in ipairs(Tracker.LOG_ORDER) do if c == Tracker.logCategory then return i end end return 1 end, function(i) Tracker.logCategory = Tracker.LOG_ORDER[i] or "General"; App.state.logDirty = true end)
    Panel.button("Logs", "Clear all logs", function() for k in pairs(Tracker.LOGS) do Tracker.LOGS[k] = {} end; Tracker.ledgerReset(); App.state.logDirty = true end, 160)
    Panel.live("Logs", function() return Tracker.logText(Tracker.logCategory, 14) end)
    Panel.label("Settings", "Settings are saved to your Discord bot server (auto-saves 5 s after a change). Without it they last for this run only.")
    Panel.live("Settings", function() return App.cloud.status end)
    Panel.button("Settings", "Save settings now", function() App.cloud.run("save") end, 200)
    Panel.button("Settings", "Load saved settings", function() App.cloud.run("load") end, 200)
    Panel.checkbox("Settings", "Show panel on start", function() return App.prefs.ShowWindow end, function(v) App.settings.set("ShowWindow", v) end)
    Panel.button("Settings", "Reset all settings to defaults", function()
        App.settings.reset()
        for _, t in ipairs(App.GENERAL) do if t.apply then pcall(t.apply, false) end end
        App.alert("Settings reset. Reopen the panel to refresh the controls.") end)
    Panel.rule("Settings")
    Panel.live("Settings", function() return "Authorization: " .. App.state.authStatus end)
    Panel.live("Settings", function() return "Last error: " .. (Tracker.LOGS.Errors[1] and Tracker.LOGS.Errors[1].msg or "none") end)
    Panel.label("Info", App.info.name .. " - " .. App.info.edition)
    Panel.label("Info", "Version " .. App.info.version .. "   |   " .. App.info.api)
    Panel.live("Info", function() return "Authorization: " .. App.state.authStatus end)
    Panel.rule("Info")
    Panel.label("Info", "Feature status:")
    Panel.label("Info", table.concat({
        "Supported: commands, general toggles, wrench, donate, trade, telephone, text & skin,",
        "calculator, item database, auto fish (experimental), auto pull, AFK, magplant scan,",
        "world info, logs.",
        "Also available: Auto Surgery (/surg), Magplant scan (/magscan), Stop All (/stopall).",
        "Also supported: casino long spin reader (Reme/Leme/Qeme/Lewa/Ceme, /sspin for short), Auto Spam, SB and SDB, and /logs (drops and collection ledger).",
        "BTK / BJ host tools: available (tiles are set from your current tile).",
        "No CGT equivalent: Anti-Lag particles, Night Vision, Anti-Portal, config file persistence.",
    }, "\n"))
    Panel.label("Info", "Privacy: the only network request is the whitelist check. Logs and settings stay local.")
end
function Panel.updateLiveText()
    if not App.prefs.ShowWindow and App.state.authorized then return end
    for id, d in pairs(Panel.dynamic) do
        if d.section == App.state.section then
            local ok, text = pcall(d.fn)
            if ok then UI.Set(id, { text = tostring(text) }) end
        end
    end
end
function Panel.drawOverlay()
    local okS, screen = pcall(Client.GetScreen)
    if not okS or type(screen) ~= "table" then return end
    local c, d = App.info.crimson, App.info.darkRed
    Render.Begin()
    Render.Rect({ x = 0, y = 0, x2 = screen.width, y2 = 4, filled = true, r = c.r, g = c.g, b = c.b, a = 255 })
    Render.Rect({ x = 12, y = 12, x2 = 246, y2 = 44, filled = true, r = App.info.charcoal.r, g = App.info.charcoal.g, b = App.info.charcoal.b, a = 215 })
    Render.Rect({ x = 12, y = 12, x2 = 18, y2 = 44, filled = true, r = c.r, g = c.g, b = c.b, a = 255 })
    local tx = 28
    if Panel.dialogs.assets.logo then
        Render.Image({ x = 22, y = 14, x2 = 42, y2 = 42, file = Panel.dialogs.LOGO })
        tx = 50
    end
    Render.Text({ x = tx, y = 16, text = "SHIFT", r = c.r, g = c.g, b = c.b, a = 255 })
    local status = App.state.authorized and "CGT  |  AUTHORIZED" or "CGT  |  LOCKED"
    Render.Text({ x = tx, y = 29, text = status, r = App.info.grey.r, g = App.info.grey.g, b = App.info.grey.b, a = 255 })
    if App.state.afkSince ~= 0 then
        Render.Rect({ x = 252, y = 12, x2 = 312, y2 = 44, filled = true, r = d.r, g = d.g, b = d.b, a = 230 })
        Render.Text({ x = 262, y = 22, text = "AFK", r = 255, g = 255, b = 255, a = 255 })
    end
    if App.state.authorized and App.prefs.GemTileOverlay and Client.WorldToScreen then
        local totals = {}
        for _, o in ipairs(World.objectsList()) do
            if o and o.id == 112 and o.pos then
                local tx = math.floor(o.pos.x / 32)
                local ty = math.floor(o.pos.y / 32)
                local key = tx * 65536 + ty
                local entry = totals[key]
                if entry then
                    entry.n = entry.n + (tonumber(o.amount) or 0)
                else
                    totals[key] = { x = tx, y = ty, n = tonumber(o.amount) or 0 }
                end
            end
        end
        local drawn = 0
        for _, e in pairs(totals) do
            if e.n > 0 then
                local okW, sx, sy = pcall(Client.WorldToScreen, e.x * 32 + 16, e.y * 32 + 16)
                if okW and sx and sy and sx >= -40 and sx <= screen.width + 40 and sy >= -40 and sy <= screen.height + 40 then
                    local txt = e.n >= 1000 and Util.commas(e.n) or tostring(e.n)
                    local hw = math.max(12, math.floor(#txt * 3.8 + 5))
                    Render.Rect({ x = sx - hw, y = sy - 9, x2 = sx + hw, y2 = sy + 9, filled = true, r = 18, g = 20, b = 26, a = 220 })
                    Render.Rect({ x = sx - hw, y = sy - 9, x2 = sx + hw, y2 = sy + 9, filled = false, thickness = 1, r = 255, g = 215, b = 60, a = 245 })
                    Render.Text({ x = sx - math.floor(#txt * 3.4), y = sy - 6, text = txt, r = 255, g = 238, b = 95, a = 255 })
                    drawn = drawn + 1
                    if drawn >= 150 then break end
                end
            end
        end
    end
    Render.Present()
end
function Panel.onUI(id, event, value)
    if id == "shift_nav" and event == "change" then
        local idx = math.floor(tonumber(value) or 1)
        if Panel.tabs[idx] then Panel.setSection(Panel.tabs[idx]); App.state.lastRefresh = 0 end
        return
    end
    if id == Panel.windowId and event == "close" then App.settings.set("ShowWindow", false); return end
    if id == "shift_retry" and event == "click" then App.state.retryAuth = true; return end
    local handler = Panel.widgets.handlers[id]
    if handler then
        local ok, err = pcall(handler, event, value)
        if not ok then Tracker.write("Errors", "UI " .. id .. ": " .. tostring(err)) end
    end
end
function Util.shutdown()
    if App.cloud and App.cloud.synced and App.state.authorized and App.cloud.encode() ~= App.cloud.last then pcall(App.cloud.push, true, 3000) end
    if App.state.btk and App.state.btk.ch then App.state.btk.ch.active = false end
    if App.state.btk and App.state.btk.auto then App.state.btk.auto.on = false end
    if Shopper then Shopper.active = false end
    if Walker then Walker.stop(true) end
    Tracker.collect.reset(); Bank.phone.autoUntil = 0; World.camera.restoreAll(); World.motion.restore()
    App.state.fish.enabled, App.state.mag.running = false, false
    App.prefs.SpamEnabled, App.state.sb.running, App.state.sdb.running = false, false, false
    pcall(Megaphone.stop)
    World.setAfk(false)
    for _, t in ipairs(App.GENERAL) do if t.apply and App.prefs[t.key] then pcall(t.apply, false) end end
    for _, h in ipairs(App.state.hooks) do pcall(Script.Off, h.event, h.name) end
    pcall(Script.Off, "OnUI", "shiftsb_ui")
    pcall(Script.Off, "OnVariant", "shiftsb_watch")
    App.state.hooks = {}
    pcall(UI.Clear)
    pcall(Render.Clear)
    pcall(Proton.Clear)
    App.print("`4Shift Proxy unloaded.")
end
App.cloud = {
    dirty = false, dirtyAt = 0, loading = false, busyUntil = 0, uid = nil,
    status = "Cloud settings: not configured (set cloudUrl and cloudSecret at the top of the script)",
    NOSAVE = { CasinoMode = true, ShowWindow = true, SpamEnabled = true, AutoPull = true, DonateMode = true, WrenchMode = true,
               TeleMode = true, GhostFly = true, TilePrediction = true, IndexedSprites = true, FrameCounter = true },
}
do
    local C = App.cloud
    local function enc(v) return (tostring(v):gsub("[^%w%-%._~]", function(c) return string.format("%%%02X", c:byte()) end)) end
    local function dec(v) return (tostring(v):gsub("%%(%x%x)", function(h) return string.char(tonumber(h, 16)) end)) end
    local function split(line) local t = {}; for f in (line .. "|"):gmatch("(.-)|") do t[#t + 1] = f end; return t end
    function C.enabled() return App.info.cloudUrl ~= "" and App.info.cloudSecret ~= "" end
    function C.userId()
        local ok, me = pcall(GetLocal)
        local uid = ok and type(me) == "table" and tonumber(me.userid or me.userID) or nil
        return (uid and uid > 0) and math.floor(uid) or nil
    end
    function C.base() return (App.info.cloudUrl:gsub("/+$", "")) end
    function C.headers() return { Authorization = "Bearer " .. App.info.cloudSecret, ["Content-Type"] = "text/plain" } end
    function C.encode()
        local lines, keys = { "v|1" }, {}
        for k in pairs(App.defaults) do if not C.NOSAVE[k] then keys[#keys + 1] = k end end
        table.sort(keys)
        for _, k in ipairs(keys) do lines[#lines + 1] = "s|" .. k .. "|" .. enc(App.prefs[k]) end
        local worlds = {}
        for wk in pairs(App.state.btkWorlds or {}) do worlds[#worlds + 1] = wk end
        table.sort(worlds)
        for _, wk in ipairs(worlds) do
            for _, k in ipairs(Arena.host.KEYS) do
                local v = App.state.btkWorlds[wk][k]
                if v ~= nil then lines[#lines + 1] = "w|" .. enc(wk) .. "|" .. k .. "|" .. enc(v) end
            end
        end
        for wk, list in pairs(Walker.wps or {}) do
            for name, p in pairs(list) do lines[#lines + 1] = "p|" .. enc(wk) .. "|" .. enc(name) .. "|" .. p.x .. "|" .. p.y end
        end
        lines[#lines + 1] = "x|fly|" .. enc(Walker.flySpeed)
        for _, k in ipairs(C.PTHT) do lines[#lines + 1] = "x|" .. k .. "|" .. enc(World.ptht[k]) end
        local head = table.remove(lines, 1)
        table.sort(lines)
        table.insert(lines, 1, head)
        return table.concat(lines, "\n")
    end
    C.PTHT = { "ray", "seed", "grow", "delay", "spray", "remote", "loop" }
    function C.extra(f)
        if f[1] == "p" and f[5] then
            local wk, name, x, y = dec(f[2]), dec(f[3]), tonumber(f[4]), tonumber(f[5])
            if x and y then Walker.wps[wk] = Walker.wps[wk] or {}; Walker.wps[wk][name] = { x = x, y = y } end
        elseif f[1] == "x" and f[2] == "fly" then
            Walker.flySpeed = tonumber(dec(f[3] or "")) or Walker.flySpeed
        elseif f[1] == "x" then
            for _, k in ipairs(C.PTHT) do
                if k == f[2] then
                    local v, kind = dec(f[3] or ""), type(World.ptht[k])
                    if kind == "boolean" then World.ptht[k] = v == "true"
                    elseif kind == "number" then World.ptht[k] = tonumber(v) or World.ptht[k]
                    else World.ptht[k] = v end
                end
            end
        end
    end
    function C.touch(key)
        if C.loading or not App.state or not App.state.authorized or C.NOSAVE[key] or not App.defaults[key] then return end
        C.dirty, C.dirtyAt = true, Script.GetTime()
    end
    function C.push(manual, timeoutMs)
        if not C.enabled() then return false, "Cloud settings are not configured." end
        local uid = C.userId()
        if not uid then return false, "Could not read your account ID." end
        pcall(Arena.host.saveWorld)
        local url, body = C.base() .. "/settings/" .. uid, C.encode()
        local ok, r = pcall(MakeRequest, url, "PUT", C.headers(), body, timeoutMs or (manual and 8000 or 4000))
        if not ok or type(r) ~= "table" then C.status = "Cloud save failed: server unreachable"; return false, C.status end
        if r.status == 401 then C.status = "Cloud save failed: wrong cloudSecret"; return false, C.status end
        if r.status == 403 then C.status = "Cloud save refused: no active CGT license for this account"; return false, C.status end
        if r.status == 0 then C.status = "Cloud save failed: no response from server (" .. tostring(r.errorMessage or r.error or "unknown") .. ")"; return false, C.status end
        if r.status ~= 200 and r.status ~= 204 then C.status = "Cloud save failed: HTTP " .. tostring(r.status); return false, C.status end
        C.dirty, C.synced, C.last, C.status = false, true, body, "Cloud settings saved " .. Bank.utc() .. " UTC"
        return true, C.status
    end
    function C.pull()
        if not C.enabled() then return false, "Cloud settings are not configured." end
        local uid = C.userId()
        if not uid then return false, "Could not read your account ID." end
        local ok, r = pcall(MakeRequest, C.base() .. "/settings/" .. uid, "GET", C.headers(), "", 8000)
        if not ok or type(r) ~= "table" then C.status = "Cloud load failed: server unreachable"; return false, C.status end
        if r.status == 0 then C.status = "Cloud load failed: no response from server (" .. tostring(r.errorMessage or r.error or "unknown") .. ")"; return false, C.status end
        if r.status == 404 then C.synced = true; C.status = "Cloud settings: nothing saved yet for this account"; return true, C.status end
        if r.status == 403 then C.status = "Cloud settings: this account has no active CGT license on the bot"; return false, C.status end
        if r.status == 401 then C.status = "Cloud settings: wrong cloudSecret"; return false, C.status end
        if r.status ~= 200 or type(r.content) ~= "string" then C.status = "Cloud load failed: HTTP " .. tostring(r.status); return false, C.status end
        local validW = {}; for _, k in ipairs(Arena.host.KEYS) do validW[k] = true end
        local n = 0
        C.loading = true
        local okp, err = pcall(function()
            for line in r.content:gmatch("[^\r\n]+") do
                local f = split(line)
                C.extra(f)
                if f[1] == "s" and f[2] and App.defaults[f[2]] and not C.NOSAVE[f[2]] then
                    App.settings.set(f[2], dec(f[3] or "")); n = n + 1
                elseif f[1] == "w" and f[2] and f[3] and validW[f[3]] then
                    local wk = dec(f[2])
                    if #wk > 0 and #wk <= 64 then
                        App.state.btkWorlds[wk] = App.state.btkWorlds[wk] or {}
                        App.state.btkWorlds[wk][f[3]] = dec(f[4] or "")
                    end
                end
            end
        end)
        C.loading = false
        if not okp then C.status = "Cloud load failed: " .. tostring(err); return false, C.status end
        pcall(Social.auto.loadNames)
        C.synced, C.last = true, C.encode()
        C.dirty, C.status = false, "Cloud settings loaded (" .. n .. " values) " .. Bank.utc() .. " UTC"
        return true, C.status
    end
    function C.run(kind)
        C.status = "Cloud settings: " .. (kind == "save" and "saving..." or "loading...")
        App.later(0, function()
            local ok, m
            if kind == "save" then ok, m = C.push(true)
            else
                ok, m = C.pull()
                if ok then pcall(Arena.host.onWorld) end
            end
            App.print((ok and "`2" or "`4") .. tostring(m))
        end)
    end
    function C.tick(now)
        if C.loading or not C.enabled() or not App.state.authorized or now < (C.nextAt or 0) then return end
        C.nextAt = now + 10000
        if App.state.btk.auto.on or (World.ptht and World.ptht.job) then return end
        if not C.synced then
            C.nextAt = now + 60000
            local _, msg = C.pull()
            if C.synced then pcall(Arena.host.onWorld); App.print(msg) end
            return
        end
        pcall(Arena.host.saveWorld)
        if C.encode() == C.last then C.dirty = false; return end
        C.dirty = true
        local ok, msg = C.push(false)
        if not ok then
            C.nextAt = now + 60000
            if msg ~= C.warned then C.warned = msg; App.print("`4" .. msg) end
        else
            C.warned = nil
        end
    end
    function C.startup()
        if not C.enabled() then return end
        local _, msg = C.pull()
        App.print(msg)
        Tracker.write("General", msg)
    end
end
App.command("cloud", "/cloud save|load|status", "Save/load your settings on the Discord bot server.", function(a)
    local sub, rest = Util.clip(a):match("^(%S*)%s*(.-)$")
    sub = (sub or ""):lower()
    if sub == "save" or sub == "load" then App.cloud.run(sub); return end
    App.print("`2" .. tostring(App.cloud.status))
end)
App.print("Starting " .. App.info.name .. " " .. App.info.edition .. " v" .. App.info.version .. "...")
App.listen("OnUI", "shift_ui", Panel.onUI)
UI.Window("shift_lock", { title = "SHIFT PROXY  |  " .. App.info.edition, x = 20, y = 70, width = 380, height = 150 })
UI.Create("text", "shift_lock_status", { parent = "shift_lock", text = "Authorization: " .. App.state.authStatus })
UI.Create("button", "shift_retry", { parent = "shift_lock", text = "Retry verification", width = 200 })
Panel.drawOverlay()
while not App.state.authorized and not App.state.unloaded do
    local ok, status = Social.authorize()
    App.state.authStatus = status
    UI.Set("shift_lock_status", { text = "Authorization: " .. status })
    Panel.drawOverlay()
    if ok then
        App.state.authorized = true; Ui.echo.console = false
        Tracker.collect.enterWorld()
        Social.auto.loadNames()
    else
        App.print("`4Access not granted: " .. status)
        App.state.retryAuth = false
        while not App.state.retryAuth and not App.state.unloaded do Sleep(250) end
    end
end
if App.state.unloaded then Util.shutdown(); KillMe(); return end
UI.Remove("shift_lock")
App.cloud.startup()
Panel.buildUI()
Arena.showWindow(App.prefs.ShowWindow)
Panel.setSection("Welcome")
App.listen("OnSendPacket",            "shift_send", App.outgoing)
App.listen("OnSendPacketRaw",         "shift_raw",  App.outgoingRaw)
App.listen("OnVariant",               "shift_var",  App.incoming)
App.listen("OnInput",                 "shift_input", function(kind, sx, sy)
    Social.body.onInput(kind, sx, sy)
    walkTap(kind, sx, sy)
end)
App.listen("OnWorldChanged",          "shift_world", function(current)
    Tracker.collect.enterWorld()
    App.later(0, function() Arena.host.onWorld(current) end)
end)
pcall(Arena.host.onWorld)
App.listen("OnDialogResult",          "shift_dlg",  function(...) pcall(Panel.dialogs.handle, ...) end)
App.listen("OnProtonResult",          "shift_assets", Panel.dialogs.onProton)
Panel.dialogs.probe()
App.listen("ProcessTankUpdatePacket", "shift_tank", App.tank)
App.print("`2Authorized. `wType `b/shift `wfor the menu, `b/shifthelp `wfor all commands, `b/imgui `wfor the classic panel, `b/stopall `wto stop everything.")
Ui.chat.send("Injected Shift Proxy")
Tracker.write("General", "Shift Proxy " .. App.info.edition .. " started.")
local hostJobs, hostTimers = {}, {}
local function runAutoHost()
function HostThread(f) hostJobs[#hostJobs + 1] = f end
function HostEvery(ms, f) hostTimers[#hostTimers + 1] = { ms = ms, f = f, at = 0 } end
if type(GetObjects) ~= "function" then
    GetObjects = function() return Client.GetObjects() end
end
if type(GetPlayerList) ~= "function" then
    GetPlayerList = function() return Client.GetPlayers() end
end
function GlobalGet(name)
    local v = nil
    if type(_G) == "table" then v = rawget(_G, name) end
    if v == nil and getfenv then
        local ok, env = pcall(getfenv, 1)
        if ok and type(env) == "table" then v = rawget(env, name) end
    end
    return v
end
HOOK_NAMES = {
    { "onvariant", "HIDE_PHONE_DIALOG" }, { "onvariant", "REME_CHAT_HOOK" }, { "onvariant", "REME_ENGINE_HOOK" },
    { "onvariant", "SPIN_BUBBLE" }, { "onvariant", "KICK_SHADOWS" }, { "onvariant", "PLAYER_RESPAWN_PULLBACK" },
    { "onsendpacket", "REME_COMMAND_HOOK" }
}
function Guard()
    return true
end
Positions, Config, HostLogs, SaveInfo, Session, LogsDirty = nil, nil, nil, nil, nil, nil
function IsChatLine(clean)
    if not clean then return false end
    if clean:find("^CP:") or clean:find("_CT:%[") then return true end
    if clean:find("^<[^>]*>%s+%S") then return true end
    return false
end
function IsCollectLine(clean)
    if not clean or IsChatLine(clean) then return false end
    local at = clean:find("Collected", 1, true)
    if not at then return false end
    if clean:sub(1, at - 1):find("[<>:]") then return false end
    return true
end
CONFIG_FILE = "host_config.txt"
DISCORD_LINK = "dc.gg/shift"
function logMsg(str)
    local tag = (Config and Config.Opt and Config.Opt.tag) or "Host"
    if LogToConsole then LogToConsole("`w[ `2" .. tag .. " `w] `0" .. str) end
end
Positions = Positions or {
    hostWheel1 = { x = 0, y = 0 },
    hostWheel2 = { x = 0, y = 0 },
    hostWheel3 = { x = 0, y = 0 },
    hostWheel4 = { x = 0, y = 0 },
    hostWheel5 = { x = 0, y = 0 },
    displayBox = { x = 0, y = 0 },
    dropSpot = { x = 0, y = 0 },
    lamp1 = { x = 0, y = 0 },
    lamp2 = { x = 0, y = 0 },
    doorGate = { x = 0, y = 0 }
}
Config = Config or {
    WorldLockItemID = 242,
    DiamondLockItemID = 1796,
    BlueGemLockItemID = 7188,
    BlackGemLockItemID = 11550,
    WinMessage = "`2WINNER `w+%d WL",
    LoseMessage = "`4House wins this one.",
    DropBetMessage = "`9[%s] `wPlace your locks on the box.",
    SpamMessage = "Waiting for player..",
    AutoSpam = false,
    SpamDelay = 10,
    SpamRainbow = false,
    SpamRandomColor = false,
    SpamIdleOnly = true,
    EnableReme = true,
    EnableQeme = true,
    EnableLeme = true,
    Enable2R = true,
    TriggerReme = "!reme",
    TriggerQeme = "!qeme",
    TriggerLeme = "!leme",
    Trigger2R = "!2r",
    Trigger1R = "!1r",
    TriggerExit = "!exit",
    MinBet = 1,
    MaxBet = 0
}
Positions.playerWheel1 = Positions.playerWheel1 or { x = 0, y = 0 }
Positions.playerWheel2 = Positions.playerWheel2 or { x = 0, y = 0 }
Positions.displayBox2 = Positions.displayBox2 or { x = 0, y = 0 }
Positions.standSpot = Positions.standSpot or { x = 0, y = 0 }
Positions.pullSpot = Positions.pullSpot or { x = 0, y = 0 }
HostLogs = HostLogs or {
    totalProfitLoss = 0,
    totalGames = 0,
    totalWins = 0,
    totalLosses = 0,
    totalTimeouts = 0,
    totalBugs = 0,
    entries = {}
}
LOG_COLORS = { WIN = "`2", LOSS = "`4", TIMEOUT = "`e", SPIN = "`3", BUG = "`4", RESET = "`6", EXIT = "`9", BET = "`1", BANK = "`b", BUY = "`5" }
function AddHostLog(typeStr, detailStr)
    local timeStamp = SafeDate("%H:%M:%S")
    local color = LOG_COLORS[typeStr] or "`w"
    local entry = { type = typeStr, text = string.format("`7%s %s%s `w%s", timeStamp, color, typeStr, detailStr) }
    table.insert(HostLogs.entries, 1, entry)
    if #HostLogs.entries > 100 then
        table.remove(HostLogs.entries)
    end
    LogsDirty = true
end
colorList = { "`1", "`2", "`3", "`4", "`5", "`6", "`7", "`8", "`9", "`0", "`q", "`w", "`e", "`r", "`a", "`s", "`c", "`&", "`@" }
CONV_DEFAULTS = {
    auto = true, afterBet = true, idle = false,
    up1 = true, up2 = true, up3 = true,
    n1 = 3, n2 = 3, n3 = 3,
    keep1 = 0, keep2 = 0, keep3 = 0,
    delay = 300,
    shatter = true, sh2 = true, sh3 = true, sh4 = true,
    phone = "53785", hidePhone = true
}
CONV_KEYS = { "auto","afterBet","idle","up1","up2","up3","n1","n2","n3","keep1","keep2","keep3","delay","shatter","sh2","sh3","sh4","phone","hidePhone" }
function ConvFill()
    Config.Conv = Config.Conv or {}
    for k, v in pairs(CONV_DEFAULTS) do
        if Config.Conv[k] == nil then Config.Conv[k] = v end
    end
end
ConvFill()
function SerializeConv()
    local out = ""
    for _, k in ipairs(CONV_KEYS) do
        local v = Config.Conv[k]
        if v == nil then v = CONV_DEFAULTS[k] end
        out = out .. string.format("Config.Conv.%s = %s\n", k, (type(v) == "string") and string.format("%q", v) or tostring(v))
    end
    return out
end
LEGACY = {}
LEGACY.OLD_MSG = {
    spin1 = "`2Spin the wheel!",
    spin2 = "`2Spin the second wheel!",
    warn10 = "`410 seconds left!",
    timeout = "`4Time's up! Kicked.",
    exitok = "`4Player left the game.",
    noexit = "`4Can't leave mid-game!",
    to1r = "`3Switched to 1R.",
    def1r = "`3Already in 1R.",
    switched = "Mode changed to %s",
    need2r = "`4Start a game first, then switch to 2R!",
    off2r = "`42R is turned off.",
    modeoff = "`4%s is turned off.",
    left = "`4Player left. Spot is open.",
    leftactive = "`4Player left mid-game. Back in `6%d`4 sec or you lose.",
    failreturn = "`4Player didn't come back. Host wins.",
    rejoin = "`2Good, you're back.",
    fake = "`4Fake spin! Player banned.",
    stopped = "`4Game stopped.",
    refund = "`4Bet refunded.",
    minbet = "`4Bet too low (min `6%d WL`4). Refunded.",
    maxbet = "`4Bet too high (max `6%d WL`4). Refunded.",
    lowbal = "`4Host balance too low. Bet refunded.",
    spinout = "`4Spun outside the wheel area. You lose!",
    spinearly = "`4Spun before the lamp turned on. You lose!",
    spindouble = "`4Double spin. You lose!",
    spintriple = "`4Triple spin. You lose!",
}
LEGACY.MID_MSG = {
    spin1 = "`9Bet locked in. `wYour spin.", spin2 = "`9Room 2 `wis yours, spin.", warn10 = "`610s on the clock.",
    timeout = "`4Clock ran out, seat released.",
    exitok = "`4Thanks for playing! See you next time.", noexit = "`4You can't leave in the middle of a game!",
    to1r = "`3Switched to 1R mode.", def1r = "`3You're already in 1R mode.", switched = "`3Game mode changed to %s.",
    need2r = "`4Start a game first, then switch to 2R!", off2r = "`42R mode is turned off.",
    modeoff = "`4%s mode is turned off.",
    left = "`4Player left. Who's next?", leftactive = "`4Player left mid-game! Come back in `6%d`4 sec or lose your bet.",
    failreturn = "`4Player didn't come back. The host wins.", rejoin = "`2Good, you're back.",
    fake = "`4Fake spin detected! Player banned.", stopped = "`4Game stopped by the host.",
    refund = "`4Bet refunded.", minbet = "`4Bet too low! Minimum is `6%d WL`4. Refunded.",
    maxbet = "`4Bet too high! Maximum is `6%d WL`4. Refunded.", lowbal = "`4Host balance is too low for this bet. Refunded.",
    spinout = "`4You spun outside the wheel area. You lose!", spinearly = "`4You spun before the lamp was on. You lose!",
    spindouble = "`4Double spin! You lose.", spintriple = "`4Triple spin! You lose."
}
MSG_DEFAULTS = {
    spin1 = "`2Spin the wheel!", spin2 = "`2Spin the second wheel!", warn10 = "`410 seconds left!",
    timeout = "`4Time's up! Kicked.",
    exitok = "`4Bye!", noexit = "`4You can't leave now!",
    to1r = "`3Switched to 1R.", def1r = "`3Already 1R.", switched = "`3Mode: %s",
    need2r = "`4Start a game first!", off2r = "`42R is off.",
    modeoff = "`4%s is off.",
    left = "`4Player left.", leftactive = "`4Player left! `6%d`4 sec to come back.",
    failreturn = "`4Player didn't return. Host wins.", rejoin = "`2Welcome back!",
    fake = "`4Fake spin! Banned.", stopped = "`4Game stopped.",
    refund = "`4Bet refunded.", minbet = "`4Min bet is `6%d WL`4. Refunded.",
    maxbet = "`4Max bet is `6%d WL`4. Refunded.", lowbal = "`4Low balance. Refunded.",
    spinout = "`4Spun outside! You lose.", spinearly = "`4Spun too early! You lose.",
    spindouble = "`4Double spin! You lose.", spintriple = "`4Triple spin! You lose."
}
LEGACY.MID_WIN, LEGACY.MID_LOSE, LEGACY.MID_DROP = "`2Congrats! You won `6%d WL`2!", "`4You lost! `wBetter luck next time!", "`9%s `w- `2Place your bet!"
LEGACY.OLD_WIN, LEGACY.OLD_LOSE, LEGACY.OLD_DROP = "You won! `1%d WL", "You lost!", "%s: Drop bet."
MSG_ORDER = {
    { "spin1", "Spin wheel" }, { "spin2", "Spin 2nd wheel" }, { "warn10", "10 sec warning" },
    { "timeout", "Timeout kick" }, { "exitok", "!exit" }, { "noexit", "!exit blocked" },
    { "to1r", "Switch to 1R" }, { "def1r", "Already 1R" }, { "switched", "Mode changed (%s)" },
    { "need2r", "2R before game" }, { "off2r", "2R off" }, { "modeoff", "Mode off (%s)" },
    { "left", "Player left" }, { "leftactive", "Left mid-game (%d sec)" }, { "failreturn", "Did not return" },
    { "rejoin", "Player back" }, { "fake", "Fake spin" }, { "stopped", "Game stopped" },
    { "refund", "Refund" }, { "minbet", "Below min (%d)" }, { "maxbet", "Above max (%d)" }, { "lowbal", "Low balance" },
    { "spinout", "Spun outside" }, { "spinearly", "Spun before lamp" }, { "spindouble", "Double spin" }, { "spintriple", "Triple spin" }
}
SB_DEFAULTS = { on = false, text = "", total = 10, delay = 181, idleOnly = true }
LEGACY.OLD_SB_TEXT = "`ciCopy `b- `0Automatic Bot! `3#`1i`3SB `4#ICopy"
TIMER_PRESETS = {
    fast   = { dCollect = 0,   dExtraBet = 1500, dLamp = 100, dHostSpin = 500, dResult = 500, dReset = 400, dNext = 300, dDrop = 1000, dMsg = 450, dLampPunch = 150, dLampGap = 300 },
    normal = { dCollect = 100, dExtraBet = 3000, dLamp = 200, dHostSpin = 600, dResult = 600, dReset = 500, dNext = 400, dDrop = 1200, dMsg = 550, dLampPunch = 200, dLampGap = 350 },
}
PRESET_NAMES = { fast = "Fast", normal = "Normal" }
function CurrentPreset()
    for key, preset in pairs(TIMER_PRESETS) do
        local same = true
        for k, v in pairs(preset) do
            if tonumber(Config.Opt[k]) ~= v then same = false break end
        end
        if same then return key end
    end
    return nil
end
TIMER_MINS = { dCollect = 0, dLamp = 50, dHostSpin = 200, dResult = 200, dReset = 200, dNext = 100, dLampPunch = 100, dLampGap = 200 }
OPT_DEFAULTS = {
    tag = "Host", lang = "en",
    betTime = 30, spinTime = 60, spin2Time = 60, respinTime = 60, rejoin = 60,
    warn10 = true, banFake = true, autosave = 30, kickShadow = true,
    ruleOutside = true, ruleLemeOut = true, ruleLamp = true, ruleMulti = true, ruleDropDuringSpin = true, spinRange = 6, bubble = true, fastWheel = true,
    dCollect = 100, dExtraBet = 3000, dLamp = 200, dHostSpin = 600, dResult = 600, dReset = 500, dNext = 400, dDrop = 1200, dMsg = 550, dLampPunch = 200, dLampGap = 350,
    delayV = 3, msgV = 3, talk = true, modfly = true, debug = false
}
BANK_DEFAULTS = { on = false, trigger = 50, amount = 25, manual = 10, wdOn = false, wdBelow = 10, wdAmount = 25 }
LAMP_DEFAULTS = { auto = false, id = 0 }
CHAMP_DEFAULTS = { on = false, minBGL = 10, cost = 10, button = "champagne", id = 17062 }
function PresetCode(preset)
    local keys = {}
    for k, v in pairs(preset) do
        if OPT_DEFAULTS[k] ~= v then keys[#keys + 1] = k end
    end
    table.sort(keys)
    local parts = {}
    for _, k in ipairs(keys) do parts[#parts + 1] = "Config.Opt." .. k .. "=n" .. tostring(preset[k]) end
    return "HB1;" .. table.concat(parts, ";")
end
PROFILE_DEFAULTS = {
    { name = "Preset 1", data = "" },
    { name = "Preset 2", data = "" },
    { name = "Preset 3", data = "" },
}
LEGACY.OLD_PROFILE_NAMES = { "Fast", "Normal", "Custom" }
function FillExtra()
    Config.Prof = Config.Prof or {}
    for i = 1, 3 do
        local d = PROFILE_DEFAULTS[i]
        if type(Config.Prof[i]) ~= "table" then Config.Prof[i] = { name = d.name, data = d.data } end
        if Config.Prof[i].name == nil then Config.Prof[i].name = d.name end
        if Config.Prof[i].data == nil then Config.Prof[i].data = d.data end
        local pr = Config.Prof[i]
        if pr.name == LEGACY.OLD_PROFILE_NAMES[i] and (pr.data == "HB1;" or pr.data == PresetCode(TIMER_PRESETS.fast)) then
            pr.name, pr.data = d.name, d.data
        end
    end
    Config.Msg = Config.Msg or {}
    for k, v in pairs(MSG_DEFAULTS) do if Config.Msg[k] == nil then Config.Msg[k] = v end end
    Config.SB = Config.SB or {}
    for k, v in pairs(SB_DEFAULTS) do if Config.SB[k] == nil then Config.SB[k] = v end end
    if Config.SB.text == LEGACY.OLD_SB_TEXT then Config.SB.text = "" end
    Config.Opt = Config.Opt or {}
    for k, v in pairs(OPT_DEFAULTS) do if Config.Opt[k] == nil then Config.Opt[k] = v end end
    Config.Bank = Config.Bank or {}
    for k, v in pairs(BANK_DEFAULTS) do if Config.Bank[k] == nil then Config.Bank[k] = v end end
    Config.Lamp = Config.Lamp or {}
    for k, v in pairs(LAMP_DEFAULTS) do if Config.Lamp[k] == nil then Config.Lamp[k] = v end end
    Config.Champ = Config.Champ or {}
    for k, v in pairs(CHAMP_DEFAULTS) do if Config.Champ[k] == nil then Config.Champ[k] = v end end
end
FillExtra()
function MsgT(key, ...)
    local fmt = (Config.Msg and Config.Msg[key]) or MSG_DEFAULTS[key] or key
    local ok, res = pcall(string.format, fmt, ...)
    if ok then return res end
    return fmt
end
function SerializeExtra()
    local out = "Config.Msg = Config.Msg or {}\nConfig.SB = Config.SB or {}\nConfig.Opt = Config.Opt or {}\nConfig.Bank = Config.Bank or {}\nConfig.Lamp = Config.Lamp or {}\nConfig.Champ = Config.Champ or {}\n"
    local function put(path, v)
        out = out .. path .. " = " .. ((type(v) == "string") and string.format("%q", v) or tostring(v)) .. "\n"
    end
    local function dump(name, tbl, defaults)
        for k, d in pairs(defaults) do
            local v = tbl[k]; if v == nil then v = d end
            put("Config." .. name .. "." .. k, v)
        end
    end
    dump("Msg", Config.Msg, MSG_DEFAULTS)
    dump("SB", Config.SB, SB_DEFAULTS)
    dump("Opt", Config.Opt, OPT_DEFAULTS)
    dump("Bank", Config.Bank, BANK_DEFAULTS)
    dump("Lamp", Config.Lamp, LAMP_DEFAULTS)
    dump("Champ", Config.Champ, CHAMP_DEFAULTS)
    out = out .. "Config.Prof = Config.Prof or {}\n"
    for i = 1, 3 do
        local pr = Config.Prof[i]
        if pr then out = out .. string.format("Config.Prof[%d] = {name=%q,data=%q}\n", i, tostring(pr.name), tostring(pr.data)) end
    end
    put("HostLogs.totalProfitLoss", HostLogs.totalProfitLoss or 0)
    put("HostLogs.totalGames", HostLogs.totalGames or 0)
    put("HostLogs.totalWins", HostLogs.totalWins or 0)
    put("HostLogs.totalLosses", HostLogs.totalLosses or 0)
    put("HostLogs.totalTimeouts", HostLogs.totalTimeouts or 0)
    put("HostLogs.totalBugs", HostLogs.totalBugs or 0)
    out = out .. "HostLogs.entries = {\n"
    for _, e in ipairs(HostLogs.entries) do
        out = out .. string.format("{type=%q,text=%q},\n", e.type, e.text)
    end
    out = out .. "}\n"
    return out
end
BASE_DEFAULTS = {
    WinMessage = "`2WINNER `w+%d WL", LoseMessage = "`4House wins this one.", DropBetMessage = "`9[%s] `wPlace your locks on the box.",
    SpamMessage = "Waiting for player..", AutoSpam = false, SpamDelay = 10, SpamRainbow = false,
    SpamRandomColor = false, SpamIdleOnly = true, EnableReme = true, EnableQeme = true, EnableLeme = true,
    Enable1R = true, Enable2R = true, TriggerReme = "!reme", TriggerQeme = "!qeme", TriggerLeme = "!leme",
    Trigger2R = "!2r", Trigger1R = "!1r", TriggerExit = "!exit", DropDirection = "right", MinBet = 1, MaxBet = 0
}
CONFIG_PATHS = {}
for _, dir in ipairs({
    "",
    "/storage/emulated/0/Android/data/com.rtsoft.growtopia/files/",
    "/data/user/0/com.rtsoft.growtopia/files/",
    "/data/data/com.rtsoft.growtopia/files/",
    "/storage/emulated/0/Download/",
    "/storage/emulated/0/",
    "/sdcard/"
}) do CONFIG_PATHS[#CONFIG_PATHS + 1] = dir .. CONFIG_FILE end
WRITE_FUNCS = { "writefile", "WriteFile", "writeFile", "SaveFile", "WriteToFile" }
READ_FUNCS = { "readfile", "ReadFile", "readFile", "LoadFile", "ReadFromFile" }
SaveInfo = SaveInfo or {}
function BuildConfigText()
    local function n(v, d) return math.floor(tonumber(v) or d or 0) end
    local function q(v) return string.format("%q", tostring(v)) end
    local out = ""
    for _, k in ipairs({ "hostWheel1", "hostWheel2", "hostWheel3", "hostWheel4", "hostWheel5", "displayBox", "displayBox2", "dropSpot", "standSpot", "pullSpot", "lamp1", "lamp2", "doorGate", "playerWheel1", "playerWheel2" }) do
        local pos = Positions[k] or { x = 0, y = 0 }
        out = out .. string.format("Positions.%s = {x=%d, y=%d}\n", k, n(pos.x), n(pos.y))
    end
    for _, k in ipairs({ "WinMessage", "LoseMessage", "DropBetMessage", "SpamMessage", "TriggerReme", "TriggerQeme", "TriggerLeme", "Trigger2R", "Trigger1R", "TriggerExit" }) do
        local v = Config[k]; if v == nil then v = BASE_DEFAULTS[k] end
        out = out .. "Config." .. k .. " = " .. q(v) .. "\n"
    end
    for _, k in ipairs({ "AutoSpam", "SpamRainbow", "SpamRandomColor", "SpamIdleOnly", "EnableReme", "EnableQeme", "EnableLeme", "Enable1R", "Enable2R" }) do
        local v = Config[k]; if v == nil then v = BASE_DEFAULTS[k] end
        out = out .. "Config." .. k .. " = " .. (v and "true" or "false") .. "\n"
    end
    out = out .. "Config.DropDirection = " .. q(Config.DropDirection or "right") .. "\n"
    for _, k in ipairs({ "SpamDelay", "MinBet", "MaxBet" }) do
        local v = Config[k]; if v == nil then v = BASE_DEFAULTS[k] end
        out = out .. "Config." .. k .. " = " .. n(v) .. "\n"
    end
    return out .. SerializeConv() .. SerializeExtra()
end
function SaveFail(msg)
    SaveInfo.status = "`4Save failed: " .. tostring(msg)
    local now = os.time()
    if not SaveInfo.failLogged or now - SaveInfo.failLogged > 120 then
        SaveInfo.failLogged = now
        logMsg(SaveInfo.status)
    end
    return false
end
function HostPack()
    local out = {}
    local function put(tag, k, v)
        local t = type(v)
        if (t == "number" or t == "boolean" or t == "string") and not tostring(v):find("[;\r\n]") then
            out[#out + 1] = tag .. t:sub(1, 1) .. ":" .. tostring(k) .. "=" .. tostring(v)
        end
    end
    for k, p in pairs(Positions or {}) do
        if type(p) == "table" and p.x and p.y and (p.x ~= 0 or p.y ~= 0) then out[#out + 1] = "P:" .. k .. "=" .. p.x .. "," .. p.y end
    end
    for k, v in pairs(Config or {}) do put("C", k, v) end
    for k, v in pairs((Config or {}).Opt or {}) do put("O", k, v) end
    return table.concat(out, ";")
end
function HostUnpack(data)
    for item in tostring(data):gmatch("[^;]+") do
        local k, x, y = item:match("^P:([%w_]+)=(%-?%d+),(%-?%d+)$")
        if k then Positions[k] = { x = tonumber(x), y = tonumber(y) } end
        local tag, t, key, v = item:match("^([CO])([nbs]):([%w_]+)=(.*)$")
        if tag then
            if t == "n" then v = tonumber(v) elseif t == "b" then v = (v == "true") end
            local into = tag == "C" and Config or Config.Opt
            if into and v ~= nil then into[key] = v end
        end
    end
end
function SaveConfigToFile()
    if not (io and io.open) then
        local data = HostPack()
        if #data > 2000 then return SaveFail("settings too large for cloud save") end
        App.settings.set("HostCfg", data)
        SaveInfo.time, SaveInfo.status = SafeDate("%H:%M:%S"), "`2Saved to cloud"
        return true
    end
    local ok, data = pcall(BuildConfigText)
    if not ok then return SaveFail(data) end
    local lastErr = "no file access"
    if io and io.open then
        local order = {}
        if SaveInfo.path then order[1] = SaveInfo.path end
        for _, path in ipairs(CONFIG_PATHS) do
            if path ~= SaveInfo.path then order[#order + 1] = path end
        end
        for _, path in ipairs(order) do
            local f, err = io.open(path, "w")
            if f then
                local wrote, werr = pcall(function() return f:write(data) end)
                pcall(function() f:close() end)
                if wrote then
                    SaveInfo.time = SafeDate("%H:%M:%S")
                    SaveInfo.path = path
                    SaveInfo.status = "`2Saved at " .. SaveInfo.time
                    return true
                end
                lastErr = tostring(werr)
            else
                lastErr = tostring(err or "cannot open the file")
            end
        end
    end
    for _, name in ipairs(WRITE_FUNCS) do
        local fn = GlobalGet(name)
        if type(fn) == "function" then
            local wrote, res = pcall(fn, CONFIG_FILE, data)
            if wrote and res ~= false then
                SaveInfo.time = SafeDate("%H:%M:%S")
                SaveInfo.path = "runner:" .. name
                SaveInfo.status = "`2Saved at " .. SaveInfo.time
                return true
            end
        end
    end
    return SaveFail(lastErr)
end
function LoadConfigFromFile()
    if not (io and io.open) then
        if (App.prefs.HostCfg or "") == "" then return false, "no saved host settings yet" end
        HostUnpack(App.prefs.HostCfg)
        return true
    end
    local content = nil
    if io and io.open then
        local order = {}
        if SaveInfo.path then order[1] = SaveInfo.path end
        for _, path in ipairs(CONFIG_PATHS) do
            if path ~= SaveInfo.path then order[#order + 1] = path end
        end
        for _, path in ipairs(order) do
            local f = io.open(path, "r")
            if f then
                local c = f:read("*all")
                f:close()
                if c and #c > 0 then
                    content = c
                    SaveInfo.path = path
                    break
                end
            end
        end
    end
    if not content then
        for _, name in ipairs(READ_FUNCS) do
            local fn = GlobalGet(name)
            if type(fn) == "function" then
                local ok, res = pcall(fn, CONFIG_FILE)
                if ok and type(res) == "string" and #res > 0 then
                    content = res
                    SaveInfo.path = "runner:" .. name
                    break
                end
            end
        end
    end
    if not content then return false, "no save file found" end
    local chunk, err
    if load then chunk, err = load(content, "=cfg") end
    if not chunk then return false, "save file is damaged: " .. tostring(err) end
    local ok, perr = pcall(chunk)
    if not ok then return false, "could not read it: " .. tostring(perr) end
    return true
end
do
    Config.Opt.delayV = nil
    Config.Opt.msgV = nil
    local okLoad, errLoad = LoadConfigFromFile()
    if okLoad and (tonumber(Config.Opt.delayV) or 0) < 3 then
        for k, v in pairs(TIMER_PRESETS.normal) do Config.Opt[k] = v end
    end
    Config.Opt.delayV = 3
    if okLoad and (tonumber(Config.Opt.msgV) or 0) < 3 then
        for k, old in pairs(LEGACY.OLD_MSG) do
            if Config.Msg[k] == old or Config.Msg[k] == LEGACY.MID_MSG[k] then Config.Msg[k] = MSG_DEFAULTS[k] end
        end
        if Config.WinMessage == LEGACY.OLD_WIN or Config.WinMessage == LEGACY.MID_WIN then Config.WinMessage = BASE_DEFAULTS.WinMessage end
        if Config.LoseMessage == LEGACY.OLD_LOSE or Config.LoseMessage == LEGACY.MID_LOSE then Config.LoseMessage = BASE_DEFAULTS.LoseMessage end
        if Config.DropBetMessage == LEGACY.OLD_DROP or Config.DropBetMessage == LEGACY.MID_DROP then Config.DropBetMessage = BASE_DEFAULTS.DropBetMessage end
        if (tonumber(Config.Opt.spinRange) or 3) == 3 then Config.Opt.spinRange = 6 end
    end
    Config.Opt.msgV = 3
    if okLoad then
        SaveInfo.status = "`2Loaded from " .. tostring(SaveInfo.path)
    else
        SaveInfo.status = "`7Not loaded: " .. tostring(errLoad)
    end
end
ConvFill()
FillExtra()
LANG_LIST = {
    { "en", "English" }, { "id", "Indonesia" }, { "ar", "Arabic (Latin)" }, { "fil", "Filipino" }, { "es", "Espanol" },
    { "pt", "Portugues" }, { "tr", "Turkce" }, { "fr", "Francais" }, { "de", "Deutsch" }, { "vi", "Vietnam (no accents)" }
}
TR = {
    en = { welcome = "Welcome", presets = "Presets", hostopts = "Host Options", profit = "Profit / Loss", ready = "Ready for players", playing = "Playing", paused = "paused",
        games = "Games", wins = "Wins", losses = "Losses", features = "All Features", commands = "Commands", settings = "Settings",
        info = "Information", setup = "Game Setup", locks = "Locks & Bank", auto = "Automation", tools = "Utilities", logs = "Game Logs",
        controls = "Controls", modes = "Game Modes", bets = "Bet Limits", spots = "Host Spots", messages = "Messages", timers = "Timers",
        rules = "Game Rules", convert = "Lock Convert", bank = "Auto Bank", drop = "Drop Locks", spam = "Auto Spam", sb = "Auto SB",
        lamp = "Auto Lamp", champ = "Champagne", calc = "Calculator", language = "Language", save = "Save", back = "Back", close = "Close",
        on = "Turn on", start = "Start", stop = "Stop" },
    id = { welcome = "Selamat datang", profit = "Untung / Rugi", ready = "Siap menerima pemain", playing = "Bermain", paused = "dijeda",
        games = "Game", wins = "Menang", losses = "Kalah", features = "Semua Fitur", commands = "Perintah", settings = "Pengaturan",
        info = "Informasi", setup = "Atur Game", locks = "Lock & Bank", auto = "Otomatis", tools = "Alat", logs = "Riwayat Game",
        controls = "Kontrol", modes = "Mode Game", bets = "Batas Taruhan", spots = "Atur Posisi", messages = "Pesan", timers = "Waktu",
        rules = "Aturan Spin", convert = "Ubah Lock", bank = "Bank Otomatis", drop = "Drop Lock", spam = "Spam Otomatis", sb = "Kirim SB",
        lamp = "Lampu Otomatis", champ = "Sampanye", calc = "Kalkulator", language = "Bahasa", save = "Simpan", back = "Kembali", close = "Tutup",
        on = "Aktifkan", start = "Mulai", stop = "Berhenti" },
    ar = { welcome = "Marhaba", profit = "Rabh / Khasara", ready = "Jahiz lel la3ebeen", playing = "Yal3ab", paused = "mawqoof",
        games = "Alo3ab", wins = "Fawz", losses = "Khasara", features = "Kol el mazaya", commands = "El awamer", settings = "El e3dadat",
        info = "Ma3lomat", setup = "E3dad el le3ba", locks = "Locks wel bank", auto = "Automatic", tools = "Adawat", logs = "Segel el le3ba",
        controls = "Etha kom", modes = "Anwa3 el le3ba", bets = "7odod el ra7an", spots = "Mawaqe3", messages = "El rasa2el", timers = "El mowaqqet",
        rules = "Qawa3ed el dawra", convert = "Tahweel lock", bank = "Bank automatic", drop = "Isqat lock", spam = "Spam automatic", sb = "Ersal SB",
        lamp = "Lamba automatic", champ = "Shampania", calc = "Alah 7asba", language = "El logha", save = "Hefz", back = "Ruju3", close = "Eghlaq",
        on = "Tashgheel", start = "Ebda2", stop = "Eqaf" },
    fil = { welcome = "Maligayang pagdating", profit = "Tubo / Lugi", ready = "Handa sa manlalaro", playing = "Naglalaro", paused = "naka-pause",
        games = "Laro", wins = "Panalo", losses = "Talo", features = "Lahat ng Feature", commands = "Mga Utos", settings = "Mga Setting",
        info = "Impormasyon", setup = "Ayos ng Laro", locks = "Lock at Bank", auto = "Awtomatiko", tools = "Mga Gamit", logs = "Tala ng Laro",
        controls = "Kontrol", modes = "Mga Mode", bets = "Limitasyon ng Taya", spots = "Mga Pwesto", messages = "Mga Mensahe", timers = "Mga Oras",
        rules = "Patakaran sa Spin", convert = "I-convert ang Lock", bank = "Auto Bank", drop = "Ihulog ang Lock", spam = "Auto Spam", sb = "Magpadala ng SB",
        lamp = "Auto Ilaw", champ = "Champagne", calc = "Calculator", language = "Wika", save = "I-save", back = "Bumalik", close = "Isara",
        on = "I-on", start = "Simulan", stop = "Ihinto" },
    es = { welcome = "Bienvenido", profit = "Ganancia / Perdida", ready = "Listo para jugadores", playing = "Jugando", paused = "en pausa",
        games = "Juegos", wins = "Ganadas", losses = "Perdidas", features = "Todas las Funciones", commands = "Comandos", settings = "Ajustes",
        info = "Informacion", setup = "Config. del Juego", locks = "Locks y Banco", auto = "Automatico", tools = "Herramientas", logs = "Registros",
        controls = "Controles", modes = "Modos de Juego", bets = "Limites de Apuesta", spots = "Posiciones", messages = "Mensajes", timers = "Tiempos",
        rules = "Reglas de Giro", convert = "Convertir Locks", bank = "Banco Auto", drop = "Soltar Locks", spam = "Spam Auto", sb = "Enviar SB",
        lamp = "Lampara Auto", champ = "Champagne", calc = "Calculadora", language = "Idioma", save = "Guardar", back = "Volver", close = "Cerrar",
        on = "Activar", start = "Iniciar", stop = "Detener" },
    pt = { welcome = "Bem-vindo", profit = "Lucro / Prejuizo", ready = "Pronto para jogadores", playing = "Jogando", paused = "pausado",
        games = "Jogos", wins = "Vitorias", losses = "Derrotas", features = "Todos os Recursos", commands = "Comandos", settings = "Ajustes",
        info = "Informacoes", setup = "Config. do Jogo", locks = "Locks e Banco", auto = "Automatico", tools = "Ferramentas", logs = "Registros",
        controls = "Controles", modes = "Modos de Jogo", bets = "Limites de Aposta", spots = "Posicoes", messages = "Mensagens", timers = "Tempos",
        rules = "Regras de Giro", convert = "Converter Locks", bank = "Banco Auto", drop = "Largar Locks", spam = "Spam Auto", sb = "Enviar SB",
        lamp = "Lampada Auto", champ = "Champagne", calc = "Calculadora", language = "Idioma", save = "Salvar", back = "Voltar", close = "Fechar",
        on = "Ativar", start = "Iniciar", stop = "Parar" },
    tr = { welcome = "Hos geldin", profit = "Kar / Zarar", ready = "Oyuncular icin hazir", playing = "Oynuyor", paused = "durduruldu",
        games = "Oyun", wins = "Galibiyet", losses = "Maglubiyet", features = "Tum Ozellikler", commands = "Komutlar", settings = "Ayarlar",
        info = "Bilgi", setup = "Oyun Ayari", locks = "Lock ve Banka", auto = "Otomatik", tools = "Araclar", logs = "Oyun Kayitlari",
        controls = "Kontroller", modes = "Oyun Modlari", bets = "Bahis Limitleri", spots = "Konumlar", messages = "Mesajlar", timers = "Sureler",
        rules = "Cevirme Kurallari", convert = "Lock Cevir", bank = "Otomatik Banka", drop = "Lock Birak", spam = "Otomatik Spam", sb = "SB Gonder",
        lamp = "Otomatik Lamba", champ = "Sampanya", calc = "Hesap Makinesi", language = "Dil", save = "Kaydet", back = "Geri", close = "Kapat",
        on = "Ac", start = "Baslat", stop = "Durdur" },
    fr = { welcome = "Bienvenue", profit = "Gain / Perte", ready = "Pret pour les joueurs", playing = "En jeu", paused = "en pause",
        games = "Parties", wins = "Victoires", losses = "Defaites", features = "Toutes les Fonctions", commands = "Commandes", settings = "Reglages",
        info = "Informations", setup = "Config. du Jeu", locks = "Locks et Banque", auto = "Automatique", tools = "Outils", logs = "Journaux",
        controls = "Controles", modes = "Modes de Jeu", bets = "Limites de Mise", spots = "Positions", messages = "Messages", timers = "Delais",
        rules = "Regles de Tour", convert = "Convertir Locks", bank = "Banque Auto", drop = "Lacher Locks", spam = "Spam Auto", sb = "Envoyer SB",
        lamp = "Lampe Auto", champ = "Champagne", calc = "Calculatrice", language = "Langue", save = "Sauver", back = "Retour", close = "Fermer",
        on = "Activer", start = "Demarrer", stop = "Arreter" },
    de = { welcome = "Willkommen", profit = "Gewinn / Verlust", ready = "Bereit fuer Spieler", playing = "Spielt", paused = "pausiert",
        games = "Spiele", wins = "Siege", losses = "Niederlagen", features = "Alle Funktionen", commands = "Befehle", settings = "Einstellungen",
        info = "Informationen", setup = "Spiel Setup", locks = "Locks und Bank", auto = "Automatik", tools = "Werkzeuge", logs = "Spielprotokoll",
        controls = "Steuerung", modes = "Spielmodi", bets = "Einsatzlimits", spots = "Positionen", messages = "Nachrichten", timers = "Zeiten",
        rules = "Dreh-Regeln", convert = "Locks tauschen", bank = "Auto Bank", drop = "Locks droppen", spam = "Auto Spam", sb = "SB senden",
        lamp = "Auto Lampe", champ = "Champagner", calc = "Rechner", language = "Sprache", save = "Speichern", back = "Zurueck", close = "Schliessen",
        on = "Aktivieren", start = "Starten", stop = "Stoppen" },
    vi = { welcome = "Chao mung", profit = "Lai / Lo", ready = "San sang don nguoi choi", playing = "Dang choi", paused = "tam dung",
        games = "Van", wins = "Thang", losses = "Thua", features = "Tat ca tinh nang", commands = "Lenh", settings = "Cai dat",
        info = "Thong tin", setup = "Cai dat game", locks = "Lock va Bank", auto = "Tu dong", tools = "Cong cu", logs = "Lich su game",
        controls = "Dieu khien", modes = "Che do game", bets = "Gioi han cuoc", spots = "Vi tri", messages = "Tin nhan", timers = "Thoi gian",
        rules = "Luat quay", convert = "Doi lock", bank = "Bank tu dong", drop = "Tha lock", spam = "Spam tu dong", sb = "Gui SB",
        lamp = "Den tu dong", champ = "Champagne", calc = "May tinh", language = "Ngon ngu", save = "Luu", back = "Quay lai", close = "Dong",
        on = "Bat", start = "Bat dau", stop = "Dung" },
}
PRESET = {
    id = { spin1 = "Putar rodanya!", spin2 = "Putar roda kedua!", warn10 = "Sisa 10 detik!", timeout = "Waktu habis! Kamu dikick.",
        exitok = "Pemain keluar dari game.", noexit = "Tidak bisa keluar saat game berjalan!", left = "Pemain keluar. Slot kosong.",
        leftactive = "Pemain keluar saat main. Kembali dalam %d detik atau kalah.", failreturn = "Pemain tidak kembali. Host menang.",
        rejoin = "Selamat datang kembali! Kamu ditarik masuk.", refund = "Taruhan dikembalikan.",
        minbet = "Taruhan terlalu kecil (min %d WL). Dikembalikan.", maxbet = "Taruhan terlalu besar (maks %d WL). Dikembalikan.",
        lowbal = "Saldo host kurang. Taruhan dikembalikan.", spinout = "Spin di luar area roda. Kamu kalah!",
        spinearly = "Spin sebelum lampu menyala. Kamu kalah!", spindouble = "Spin dua kali. Kamu kalah!", spintriple = "Spin tiga kali. Kamu kalah!",
        win = "Kamu menang! `1%d WL", lose = "Kamu kalah!", drop = "%s: Taruh betmu." },
    ar = { spin1 = "Dawwer el ajala!", spin2 = "Dawwer el ajala el thaniya!", warn10 = "Baqi 10 thawani!", timeout = "Khalas el wa2t! Etrodt.",
        exitok = "El la3eb tala3 men el le3ba.", noexit = "Ma te2dar tkhrog wa2t el le3ba!", left = "El la3eb tala3. El makan fady.",
        leftactive = "El la3eb tala3 wasat el le3ba. Erga3 khilal %d thanya aw tkhsar.", failreturn = "El la3eb ma rege3. El host faz.",
        rejoin = "Marhaba men gdeed! Ba7ebak.", refund = "Etraga3 el ra7an.", minbet = "El ra7an so3ayyar (a2al %d WL). Etraga3.",
        maxbet = "El ra7an kbeer (a2sa %d WL). Etraga3.", lowbal = "Ra9eed el host mesh kafi. Etraga3 el ra7an.",
        spinout = "Dawwart barra el mante2a. Khesret!", spinearly = "Dawwart 2abl el lamba. Khesret!", spindouble = "Dawra mazdoga. Khesret!",
        spintriple = "Talat dawrat. Khesret!", win = "Rbe7t! `1%d WL", lose = "Khesret!", drop = "%s: Ez3 el ra7an." },
    fil = { spin1 = "I-spin ang gulong!", spin2 = "I-spin ang pangalawang gulong!", warn10 = "10 segundo na lang!", timeout = "Naubos ang oras! Na-kick.",
        exitok = "Umalis ang manlalaro.", noexit = "Hindi pwedeng umalis habang may laro!", left = "Umalis ang manlalaro. Bukas na ang puwesto.",
        leftactive = "Umalis ang manlalaro habang naglalaro. Bumalik sa loob ng %d segundo o talo.", failreturn = "Hindi bumalik ang manlalaro. Panalo ang host.",
        rejoin = "Welcome back! Hinila ka papasok.", refund = "Naibalik ang taya.", minbet = "Masyadong maliit ang taya (min %d WL). Naibalik.",
        maxbet = "Masyadong malaki ang taya (max %d WL). Naibalik.", lowbal = "Kulang ang balanse ng host. Naibalik ang taya.",
        spinout = "Nag-spin sa labas ng lugar. Talo ka!", spinearly = "Nag-spin bago bumukas ang ilaw. Talo ka!", spindouble = "Dalawang beses nag-spin. Talo ka!",
        spintriple = "Tatlong beses nag-spin. Talo ka!", win = "Panalo ka! `1%d WL", lose = "Talo ka!", drop = "%s: Ibaba ang taya." },
    es = { spin1 = "Gira la rueda!", spin2 = "Gira la segunda rueda!", warn10 = "Quedan 10 segundos!", timeout = "Se acabo el tiempo! Expulsado.",
        exitok = "El jugador salio del juego.", noexit = "No puedes salir en medio del juego!", left = "El jugador se fue. Lugar libre.",
        leftactive = "El jugador se fue en pleno juego. Vuelve en %d seg o pierde.", failreturn = "El jugador no volvio. Gana el host.",
        rejoin = "Bienvenido de vuelta! Te jalo.", refund = "Apuesta devuelta.", minbet = "Apuesta muy baja (min %d WL). Devuelta.",
        maxbet = "Apuesta muy alta (max %d WL). Devuelta.", lowbal = "El host no tiene saldo. Apuesta devuelta.",
        spinout = "Giraste fuera del area. Pierdes!", spinearly = "Giraste antes de la luz. Pierdes!", spindouble = "Doble giro. Pierdes!",
        spintriple = "Triple giro. Pierdes!", win = "Ganaste! `1%d WL", lose = "Perdiste!", drop = "%s: Suelta tu apuesta." },
    pt = { spin1 = "Gire a roleta!", spin2 = "Gire a segunda roleta!", warn10 = "Faltam 10 segundos!", timeout = "Tempo esgotado! Expulso.",
        exitok = "O jogador saiu do jogo.", noexit = "Nao da pra sair no meio do jogo!", left = "O jogador saiu. Vaga livre.",
        leftactive = "O jogador saiu no meio do jogo. Volte em %d seg ou perde.", failreturn = "O jogador nao voltou. O host ganha.",
        rejoin = "Bem-vindo de volta! Puxando voce.", refund = "Aposta devolvida.", minbet = "Aposta muito baixa (min %d WL). Devolvida.",
        maxbet = "Aposta muito alta (max %d WL). Devolvida.", lowbal = "Saldo do host insuficiente. Aposta devolvida.",
        spinout = "Girou fora da area. Voce perdeu!", spinearly = "Girou antes da luz. Voce perdeu!", spindouble = "Giro duplo. Voce perdeu!",
        spintriple = "Giro triplo. Voce perdeu!", win = "Voce ganhou! `1%d WL", lose = "Voce perdeu!", drop = "%s: Jogue a aposta." },
    tr = { spin1 = "Carki cevir!", spin2 = "Ikinci carki cevir!", warn10 = "Son 10 saniye!", timeout = "Sure doldu! Atildin.",
        exitok = "Oyuncu oyundan cikti.", noexit = "Oyun sirasinda cikamazsin!", left = "Oyuncu ayrildi. Yer bos.",
        leftactive = "Oyuncu oyun sirasinda ayrildi. %d sn icinde don yoksa kaybedersin.", failreturn = "Oyuncu donmedi. Host kazandi.",
        rejoin = "Tekrar hos geldin! Cekiliyorsun.", refund = "Bahis iade edildi.", minbet = "Bahis cok dusuk (min %d WL). Iade edildi.",
        maxbet = "Bahis cok yuksek (maks %d WL). Iade edildi.", lowbal = "Host bakiyesi yetersiz. Bahis iade edildi.",
        spinout = "Alan disinda cevirdin. Kaybettin!", spinearly = "Isik yanmadan cevirdin. Kaybettin!", spindouble = "Cift cevirme. Kaybettin!",
        spintriple = "Uc kez cevirme. Kaybettin!", win = "Kazandin! `1%d WL", lose = "Kaybettin!", drop = "%s: Bahsi birak." },
    fr = { spin1 = "Tourne la roue!", spin2 = "Tourne la deuxieme roue!", warn10 = "Plus que 10 secondes!", timeout = "Temps ecoule! Expulse.",
        exitok = "Le joueur a quitte la partie.", noexit = "Impossible de partir en pleine partie!", left = "Le joueur est parti. Place libre.",
        leftactive = "Le joueur est parti en pleine partie. Retour sous %d sec ou defaite.", failreturn = "Le joueur n'est pas revenu. L'hote gagne.",
        rejoin = "Bon retour! Je te tire.", refund = "Mise remboursee.", minbet = "Mise trop basse (min %d WL). Remboursee.",
        maxbet = "Mise trop haute (max %d WL). Remboursee.", lowbal = "Solde de l'hote insuffisant. Mise remboursee.",
        spinout = "Tour hors de la zone. Perdu!", spinearly = "Tour avant la lampe. Perdu!", spindouble = "Double tour. Perdu!",
        spintriple = "Triple tour. Perdu!", win = "Gagne! `1%d WL", lose = "Perdu!", drop = "%s: Deposez la mise." },
    de = { spin1 = "Dreh das Rad!", spin2 = "Dreh das zweite Rad!", warn10 = "Noch 10 Sekunden!", timeout = "Zeit abgelaufen! Gekickt.",
        exitok = "Spieler hat das Spiel verlassen.", noexit = "Mitten im Spiel nicht moeglich!", left = "Spieler ist weg. Platz frei.",
        leftactive = "Spieler ging mitten im Spiel. Zurueck in %d Sek. oder verloren.", failreturn = "Spieler kam nicht zurueck. Host gewinnt.",
        rejoin = "Willkommen zurueck! Du wirst gezogen.", refund = "Einsatz zurueck.", minbet = "Einsatz zu niedrig (min %d WL). Zurueck.",
        maxbet = "Einsatz zu hoch (max %d WL). Zurueck.", lowbal = "Host hat zu wenig Guthaben. Einsatz zurueck.",
        spinout = "Ausserhalb gedreht. Verloren!", spinearly = "Vor der Lampe gedreht. Verloren!", spindouble = "Doppelt gedreht. Verloren!",
        spintriple = "Dreimal gedreht. Verloren!", win = "Gewonnen! `1%d WL", lose = "Verloren!", drop = "%s: Einsatz droppen." },
    vi = { spin1 = "Quay banh xe di!", spin2 = "Quay banh xe thu hai!", warn10 = "Con 10 giay!", timeout = "Het gio! Bi kick.",
        exitok = "Nguoi choi da roi game.", noexit = "Khong the roi khi dang choi!", left = "Nguoi choi da roi. Cho trong.",
        leftactive = "Nguoi choi roi giua game. Quay lai trong %d giay hoac thua.", failreturn = "Nguoi choi khong quay lai. Host thang.",
        rejoin = "Chao mung tro lai! Dang keo vao.", refund = "Da hoan tien cuoc.", minbet = "Cuoc qua thap (toi thieu %d WL). Da hoan.",
        maxbet = "Cuoc qua cao (toi da %d WL). Da hoan.", lowbal = "Host khong du so du. Da hoan cuoc.",
        spinout = "Quay ngoai khu vuc. Ban thua!", spinearly = "Quay truoc khi den bat. Ban thua!", spindouble = "Quay hai lan. Ban thua!",
        spintriple = "Quay ba lan. Ban thua!", win = "Ban thang! `1%d WL", lose = "Ban thua!", drop = "%s: Tha cuoc." },
}
function T(key)
    local lang = Config.Opt and Config.Opt.lang or "en"
    local tbl = TR[lang]
    return (tbl and tbl[key]) or TR.en[key] or key
end
function ApplyLangMessages(lang)
    for k, v in pairs(MSG_DEFAULTS) do Config.Msg[k] = v end
    Config.WinMessage = BASE_DEFAULTS.WinMessage
    Config.LoseMessage = BASE_DEFAULTS.LoseMessage
    Config.DropBetMessage = BASE_DEFAULTS.DropBetMessage
    local pre = PRESET[lang]
    if not pre then return end
    for k, v in pairs(pre) do
        if k == "win" then Config.WinMessage = v
        elseif k == "lose" then Config.LoseMessage = v
        elseif k == "drop" then Config.DropBetMessage = v
        else Config.Msg[k] = ((k == "spin1" or k == "spin2" or k == "rejoin") and "`2" or "`4") .. v end
    end
end
function ReloadConfig()
    local ok, err = LoadConfigFromFile()
    ConvFill()
    FillExtra()
    if ok then
        SaveInfo.status = "`2Reloaded from " .. tostring(SaveInfo.path)
    else
        SaveInfo.status = "`4Reload failed: " .. tostring(err)
    end
    return ok, err
end
function ResetConfig(all)
    for k, v in pairs(BASE_DEFAULTS) do Config[k] = v end
    Config.Conv = {}
    Config.Msg = {}
    Config.SB = {}
    Config.Opt = {}
    Config.Bank = {}
    Config.Lamp = {}
    Config.Champ = {}
    if all then Config.Prof = {} end
    ConvFill()
    FillExtra()
    if all then
        for k in pairs(Positions) do Positions[k] = { x = 0, y = 0 } end
        HostLogs.entries = {}
        HostLogs.totalProfitLoss = 0
        HostLogs.totalGames = 0
        HostLogs.totalWins = 0
        HostLogs.totalLosses = 0
        HostLogs.totalTimeouts = 0
        HostLogs.totalBugs = 0
    end
    return SaveConfigToFile()
end
BACKUP_POS = { "hostWheel1", "hostWheel2", "hostWheel3", "hostWheel4", "hostWheel5", "displayBox", "displayBox2", "dropSpot", "standSpot", "pullSpot", "lamp1", "lamp2", "doorGate", "playerWheel1", "playerWheel2" }
function bEsc(str)
    return (str:gsub("[%%;=|\r\n]", function(c) return string.format("%%%02X", c:byte()) end))
end
function bUnesc(str)
    return (str:gsub("%%(%x%x)", function(h) return string.char(tonumber(h, 16)) end))
end
function BackupGroups()
    return {
        { path = "Config",       tbl = Config,       defaults = BASE_DEFAULTS },
        { path = "Config.Conv",  tbl = Config.Conv,  defaults = CONV_DEFAULTS },
        { path = "Config.Msg",   tbl = Config.Msg,   defaults = MSG_DEFAULTS },
        { path = "Config.SB",    tbl = Config.SB,    defaults = SB_DEFAULTS },
        { path = "Config.Opt",   tbl = Config.Opt,   defaults = OPT_DEFAULTS },
        { path = "Config.Bank",  tbl = Config.Bank,  defaults = BANK_DEFAULTS },
        { path = "Config.Lamp",  tbl = Config.Lamp,  defaults = LAMP_DEFAULTS },
        { path = "Config.Champ", tbl = Config.Champ, defaults = CHAMP_DEFAULTS },
    }
end
function BackupCode(noSpots)
    local parts = {}
    for _, g in ipairs(BackupGroups()) do
        local keys = {}
        for k in pairs(g.defaults) do keys[#keys + 1] = k end
        table.sort(keys)
        for _, k in ipairs(keys) do
            local d, v = g.defaults[k], g.tbl[k]
            if v ~= nil and v ~= d then
                local kind, enc = type(d), nil
                if kind == "boolean" then enc = "b" .. (v and "1" or "0")
                elseif kind == "number" then enc = "n" .. tostring(math.floor(tonumber(v) or 0))
                else enc = "s" .. bEsc(tostring(v)) end
                parts[#parts + 1] = g.path .. "." .. k .. "=" .. enc
            end
        end
    end
    for _, name in ipairs(noSpots and {} or BACKUP_POS) do
        local pos = Positions[name]
        if pos and (pos.x ~= 0 or pos.y ~= 0) then
            parts[#parts + 1] = "Positions." .. name .. "=p" .. math.floor(pos.x) .. "," .. math.floor(pos.y)
        end
    end
    return "HB1;" .. table.concat(parts, ";")
end
function ImportCode(code)
    code = tostring(code or ""):gsub("^%s+", ""):gsub("%s+$", "")
    if code:sub(1, 4) ~= "HB1;" then return false, "that is not a backup code" end
    local lookup = {}
    for _, g in ipairs(BackupGroups()) do
        for k, d in pairs(g.defaults) do lookup[g.path .. "." .. k] = { g = g, k = k, t = type(d) } end
    end
    local count = 0
    for piece in code:sub(5):gmatch("[^;]+") do
        local path, enc = piece:match("^([%w_%.]+)=(.+)$")
        if path then
            local tag, rest = enc:sub(1, 1), enc:sub(2)
            local info = lookup[path]
            if info then
                local v = nil
                if info.t == "boolean" and tag == "b" then v = (rest == "1")
                elseif info.t == "number" and tag == "n" then v = tonumber(rest)
                elseif info.t == "string" and tag == "s" then v = bUnesc(rest) end
                if v ~= nil then
                    info.g.tbl[info.k] = v
                    count = count + 1
                end
            elseif path:sub(1, 10) == "Positions." and tag == "p" then
                local name = path:sub(11)
                local x, y = rest:match("^(-?%d+),(-?%d+)$")
                if x and Positions[name] ~= nil then
                    Positions[name] = { x = tonumber(x), y = tonumber(y) }
                    count = count + 1
                end
            end
        end
    end
    if count == 0 then return false, "nothing in the code could be used" end
    ConvFill()
    FillExtra()
    SaveConfigToFile()
    return true, count
end
function ProfileActive()
    local cur = BackupCode(true)
    for i = 1, 3 do
        if Config.Prof[i] and Config.Prof[i].data ~= "" and Config.Prof[i].data == cur then return i end
    end
    return nil
end
function ProfileSave(i)
    if Config.Prof[i] then Config.Prof[i].data = BackupCode(true) end
end
function ProfileLoad(i)
    local pr = Config.Prof[i]
    if not pr then return false end
    local code = pr.data
    if not code or code == "" then return false, "this preset is empty, save your settings in it first" end
    ResetConfig(false)
    if code and code ~= "" and code ~= "HB1;" then
        local ok, res = ImportCode(code)
        if not ok then return false, res end
    end
    return true
end
local waited = 0
HostEvery(5000, function()
        waited = waited + 5
        local every = tonumber(Config.Opt.autosave) or 0
        if every > 0 and waited >= every then
            waited = 0
            if LogsDirty then
                LogsDirty = false
                SaveConfigToFile()
            end
        end
end)
Config.Trigger1R = Config.Trigger1R or "!1r"
Config.Enable1R = Config.Enable1R ~= false
Config.DropDirection = Config.DropDirection or "right"
Config.Trigger2R = Config.Trigger2R or "!2r"
Config.TriggerExit = Config.TriggerExit or "!exit"
Session = {
    active = false,
    onHold = false,
    mode = "reme",
    is2R = false,
    playerNetId = nil,
    playerUserId = nil,
    playerName = nil,
    betAmount = 0,
    rawBetItems = {},
    hostSpin = nil,
    playerSpin1 = nil,
    playerSpin2 = nil,
    step = "IDLE",
    heldStep = "IDLE",
    sessionToken = 0,
    accumulatedBets = {},
    collectingWindow = false,
    gateOpen = false,
    lamp1On = false,
    lampsReady = false,
    spinCount = 0,
    forced = false,
    convertTime = 0,
    lamp2On = false,
    rngSeedCounter = 12345
}
function cleanText(str)
    if not str then return "" end
    return (str:gsub("`%S", ""):gsub("%s+$", ""):gsub("^%s+", ""))
end
function IsDev()
    return true
end
function DevLog(msg)
    if Config.Opt and Config.Opt.debug and IsDev() then logMsg("`3[dbg] `w" .. msg) end
end
recentHost = {}
function RecentHostMsg(text)
    local key = cleanText(tostring(text or "")):lower()
    local now = os.time()
    for i = #recentHost, 1, -1 do
        local e = recentHost[i]
        if now - e.t > 20 then
            table.remove(recentHost, i)
        elseif e.k == key then
            return true
        end
    end
    return false
end
function sendInstantNow(msg)
    recentHost[#recentHost + 1] = { k = cleanText(tostring(msg)):lower(), t = os.time() }
    if #recentHost > 40 then table.remove(recentHost, 1) end
    SendPacket(2, "action|input\n|text|" .. msg)
end
msgQueue, msgWorker = {}, false
function sendInstant(msg, extra)
    if msg == nil or msg == "" or (Config.Opt and Config.Opt.talk == false) then return end
    if not Guard() then return end
    extra = tonumber(extra) or 0
    local d = (tonumber(Config.Opt and Config.Opt.dMsg) or 0) + extra
    if d <= 0 and #msgQueue == 0 then
        sendInstantNow(msg)
        return
    end
    msgQueue[#msgQueue + 1] = { text = msg, extra = extra }
    if msgWorker then return end
    msgWorker = true
    HostThread(function()
        while #msgQueue > 0 do
            local item = msgQueue[1]
            local dd = (tonumber(Config.Opt and Config.Opt.dMsg) or 0) + item.extra
            if dd > 0 and Sleep then Sleep(dd) end
            table.remove(msgQueue, 1)
            pcall(sendInstantNow, item.text)
        end
        msgWorker = false
    end)
end
function GetMyPos()
    local p = GetLocal and GetLocal() or nil
    if p then
        if p.pos then return math.floor(p.pos.x / 32), math.floor(p.pos.y / 32)
        elseif p.pos_x and p.pos_y then return math.floor(p.pos_x / 32), math.floor(p.pos_y / 32)
        elseif p.tile_x and p.tile_y then return p.tile_x, p.tile_y end
    end
    return 0, 0
end
function MoveTo(x, y)
    if x == nil or y == nil or (tonumber(x) == 0 and tonumber(y) == 0) then return end
    if FindPath then
        FindPath(x, y)
        if Sleep then Sleep(300) end
    else
        SendPacket(3, string.format("action|walk\nx|%d\ny|%d", x * 32, y * 32))
        if Sleep then Sleep(200) end
    end
end
function PunchDirect(x, y)
    if not x or not y or (x == 0 and y == 0) then return end
    local p = GetLocal and GetLocal() or nil
    if p and p.pos and SendPacketRaw then
        SendPacketRaw(false, { type = 3, x = p.pos.x, y = p.pos.y, px = x, py = y, value = 18, state = 16 })
    end
end
function NameKey(n)
    local c = cleanText(tostring(n or "")):lower()
    c = c:gsub("%b[]", ""):gsub("%b()", "")
    for _ = 1, 3 do
        local before = c
        c = c:gsub("^%s*dr%.?%s*", ""):gsub("^%s*mr%.?%s*", "")
        c = c:gsub("^%s*mrs%.?%s*", ""):gsub("^%s*ms%.?%s*", "")
        c = c:gsub("^%s*the%s+", "")
        c = c:gsub("%s+of%s+the%s+legend%s*$", "")
        c = c:gsub("%s+of%s+legend%s*$", "")
        c = c:gsub("%s+legend%s*$", "")
        if c == before then break end
    end
    c = c:gsub("[%s%p]", "")
    return c
end
function SameName(a, b)
    local ka, kb = NameKey(a), NameKey(b)
    return ka ~= "" and ka == kb
end
function PlayerUserIdByNetId(netid)
    if not GetPlayerList or not netid then return nil end
    for _, p in pairs(GetPlayerList()) do
        if p and tonumber(p.netid) == tonumber(netid) then
            return tonumber(p.userid or p.userID or p.user_id or p.uid)
        end
    end
    return nil
end
function PlayerMatchesSession(p)
    if not p then return false end
    local uid = tonumber(p.userid or p.userID or p.user_id or p.uid)
    if Session.playerUserId and uid then return uid == tonumber(Session.playerUserId) end
    return SameName(p.name, Session.playerName)
end
function TextKey(t)
    local c = cleanText(tostring(t or "")):lower()
    return (c:gsub("[%s%p]", ""))
end
function ContainsName(text, name)
    local kn = NameKey(name)
    if kn == "" then return false end
    return TextKey(text):find(kn, 1, true) ~= nil
end
function GetRandom(min, max)
    if min >= max then return min end
    Session.rngSeedCounter = (Session.rngSeedCounter * 1103515245 + 12345) % 2147483648
    local norm = Session.rngSeedCounter / 2147483648
    return math.floor(min + norm * (max - min + 1))
end
function GetRandomHostWheel()
    local set = {}
    for n = 1, 5 do
        local w = Positions["hostWheel" .. n]
        if w and w.x ~= 0 and w.y ~= 0 then set[#set + 1] = { n = n, x = w.x, y = w.y } end
    end
    if #set == 0 then return { x = 0, y = 0 } end
    local w = set[GetRandom(1, #set)]
    Session.lastHostWheel = w.n
    return { x = w.x, y = w.y }
end
function lampValid(pos)
    return pos and pos.x ~= 0 and pos.y ~= 0
end
function ReadExplicitBlockState(pos)
    if not pos or not GetTile then return nil end
    local ok, tile = pcall(GetTile, pos.x, pos.y)
    if not ok or not tile then return nil end
    for _, key in ipairs({ "isOpen", "open", "opened" }) do
        if type(tile[key]) == "boolean" then return tile[key] end
        if type(tile[key]) == "number" and (tile[key] == 0 or tile[key] == 1) then return tile[key] == 1 end
    end
    for _, key in ipairs({ "is_on", "isOn", "active", "enabled" }) do
        if type(tile[key]) == "boolean" then return tile[key] end
    end
    if type(tile.state) == "boolean" then return tile.state end
    return nil
end
deskBusy = false
payoutBusy = false
function nap(ms) if Sleep then Sleep(ms) end end
function WaitPayout()
    local g = 0
    while payoutBusy and g < 300 do nap(100) g = g + 1 end
end
function StandPosition()
    local p = Positions.standSpot
    if p and p.x ~= 0 and p.y ~= 0 then return p end
    return nil
end
function ReturnToStandSpot()
    if not Session.active or Session.onHold then return end
    local p = StandPosition()
    if not p then return end
    local mx, my = GetMyPos()
    if mx ~= p.x or my ~= p.y then MoveTo(p.x, p.y) end
end
function AtDisplayBox()
    return true
end
LOCK_ITEM_IDS = { [242] = true, [1796] = true, [7188] = true, [11550] = true }
function ReadWorldObjects()
    local getter = GetObjectList or GetObjects
    if type(getter) ~= "function" then return nil end
    local ok, objects = pcall(getter)
    if not ok or type(objects) ~= "table" then return nil end
    return objects
end
function ObjectDetails(obj)
    if type(obj) ~= "table" then return nil end
    local itemId = tonumber(obj.itemid or obj.item_id or obj.itemID or obj.id)
    local objectId = tonumber(obj.oid or obj.objectid or obj.object_id)
    local ox, oy
    local coordsArePixels = true
    if type(obj.pos) == "table" then
        ox, oy = tonumber(obj.pos.x), tonumber(obj.pos.y)
    elseif obj.pos_x ~= nil or obj.pos_y ~= nil or obj.posX ~= nil or obj.posY ~= nil then
        ox = tonumber(obj.pos_x or obj.posX)
        oy = tonumber(obj.pos_y or obj.posY)
    else
        ox, oy = tonumber(obj.x), tonumber(obj.y)
    end
    if not ox or not oy or not objectId or not itemId then return nil end
    local tx, ty = math.floor(ox / 32), math.floor(oy / 32)
    return itemId, objectId, ox, oy, tx, ty
end
function ObjectsNearBox(db)
    local found = {}
    if not db or type(db) ~= "table" or (tonumber(db.x) or 0) == 0 and (tonumber(db.y) or 0) == 0 then
        return found
    end
    local objects = ReadWorldObjects()
    if not objects then return found end
    local boxX, boxY = tonumber(db.x), tonumber(db.y)
    local minX, maxX = boxX * 32 - 16, (boxX + 1) * 32 + 16
    local minY, maxY = boxY * 32 - 16, (boxY + 1) * 32 + 16
    for _, obj in pairs(objects) do
        local itemId, objectId, ox, oy, tx, ty = ObjectDetails(obj)
        if objectId and itemId and LOCK_ITEM_IDS[itemId]
            and ox >= minX and ox <= maxX
            and oy >= minY and oy <= maxY then
            found[#found + 1] = { oid = objectId, itemid = itemId, amount = tonumber(obj.amount or obj.count) or 1, x = ox, y = oy, tx = tx, ty = ty }
        end
    end
    return found
end
function BeginBetCollection()
    Session.collectingWindow = true
    Session.accumulatedBets = {}
    Session.lastBetCollectionAt = (os and os.clock and os.clock()) or 0
    Session.betQuietRemaining = math.max(0, tonumber(Config.Opt.dExtraBet) or 3000)
    Session.step = "COLLECTING"
    Session.sessionToken = Session.sessionToken + 1
    local collectToken = Session.sessionToken
    HostThread(function()
        local quietMs = math.max(0, tonumber(Config.Opt.dExtraBet) or 3000)
        local waitedMs = 0
        local maxWaitMs = quietMs + 15000
        while waitedMs < maxWaitMs do
            if not Session.active or Session.onHold or Session.sessionToken ~= collectToken then return end
            if Sleep then Sleep(100) end
            waitedMs = waitedMs + 100
            if waitedMs % 500 == 0 then CollectFromDisplayBoxes() end
            Session.betQuietRemaining = math.max(0, (tonumber(Session.betQuietRemaining) or quietMs) - 100)
            if (tonumber(Session.betQuietRemaining) or 0) <= 0 then break end
        end
        if not Session.active or Session.onHold or Session.sessionToken ~= collectToken then return end
        if Sleep then Sleep(300) end
        if not Session.active or Session.onHold or Session.sessionToken ~= collectToken then return end
        Session.collectingWindow = false
        local totalVal = 0
        local rawMap = {}
        for _, b in pairs(Session.accumulatedBets) do
            local val = tonumber(b.amount) or 0
            if b.id == 1796 then val = val * 100
            elseif b.id == 7188 then val = val * 10000
            elseif b.id == 11550 then val = val * 1000000 end
            totalVal = totalVal + val
            rawMap[b.id] = (rawMap[b.id] or 0) + (tonumber(b.amount) or 0)
        end
        local refundList = {}
        for id, amt in pairs(rawMap) do table.insert(refundList, { id = id, amount = amt }) end
        if totalVal < Config.MinBet then
            RefundBet(refundList, "Sorry, but the minimum is " .. BetText(Config.MinBet) .. ". Bet returned.")
            ResetRoundPreserveGame()
            Session.step = "WAITING_BET"
            local modeTag = Session.mode:upper() .. " " .. (Session.is2R and "2R" or "1R")
            sendInstant(Config.DropBetMessage:format(modeTag), Config.Opt.dDrop)
            ResetTieLamps()
            StartTimer(Session.sessionToken, Config.Opt.betTime, function()
                DoTimeout()
            end)
            return
        end
        if Config.MaxBet > 0 and totalVal > Config.MaxBet then
            RefundBet(refundList, "Sorry, the max is " .. BetText(Config.MaxBet) .. ". Bet returned.")
            ResetRoundPreserveGame()
            Session.step = "WAITING_BET"
            local modeTag = Session.mode:upper() .. " " .. (Session.is2R and "2R" or "1R")
            sendInstant(Config.DropBetMessage:format(modeTag), Config.Opt.dDrop)
            ResetTieLamps()
            StartTimer(Session.sessionToken, Config.Opt.betTime, function()
                DoTimeout()
            end)
            return
        end
        local requiredMult = (Session.mode == "leme") and 4 or 3
        if (totalVal * requiredMult) > GetTotalWealth() then
            RefundBet(refundList, "Sorry, the host balance is too low for that bet. Bet returned.")
            ResetRoundPreserveGame()
            Session.step = "WAITING_BET"
            local modeTag = Session.mode:upper() .. " " .. (Session.is2R and "2R" or "1R")
            sendInstant(Config.DropBetMessage:format(modeTag), Config.Opt.dDrop)
            ResetTieLamps()
            StartTimer(Session.sessionToken, Config.Opt.betTime, function()
                DoTimeout()
            end)
            return
        end
        Session.betAmount = totalVal
        Session.rawBetItems = refundList
        sendInstant("`2Collected `w" .. FormatLockAmount(totalVal))
        Session.hostSpin = nil
        Session.playerSpin1 = nil
        Session.playerSpin2 = nil
        Session.step = "WAITING_PLAYER_SPIN"
        if Config.Champ.on and Session.betAmount >= (tonumber(Config.Champ.minBGL) or 10) * 10000 then
            BuyAndUseChampagne()
        end
        AddHostLog("BET", cleanText(Session.playerName or "?") .. " bet `6" .. FormatLockAmount(Session.betAmount or 0) .. " `7" .. Session.mode:upper() .. (Session.is2R and " 2R" or " 1R"))
        HostThread(function() AutoConvertAfterBet() end)
        local lampToken = Session.sessionToken
        HostThread(function()
            hostSetupBusy = true
            local function stale()
                return (not Session.active) or Session.forced or Session.sessionToken ~= lampToken
            end
            local okSetup, setupErr = pcall(function()
                WaitPayout()
                if stale() then return end
                ReturnToStandSpot()
                if Sleep then Sleep(150) end
                if stale() then return end
                HostWait(Config.Opt.dCollect)
                local okEnsure, ensureErr = pcall(EnsureLamps)
                if not okEnsure then logMsg("`4Ensure lamps error: `w" .. tostring(ensureErr)) end
                if stale() then return end
                local okOpen, openErr = pcall(OpenLamps)
                if not okOpen then logMsg("`4Open lamps error: `w" .. tostring(openErr)) end
                if stale() then return end
                HostWait(Config.Opt.dLamp)
                ReturnToStandSpot()
                if Sleep then Sleep(150) end
                if stale() then return end
                if lampValid(Positions.lamp1) and not Session.lamp1Live then
                    logMsg("`4Lamp 1 may not have opened; check its configured tile")
                end
                if Session.is2R and lampValid(Positions.lamp2) and not Session.lamp2Live then
                    logMsg("`4Lamp 2 may not have opened; check its configured tile")
                end
                if Session.step == "WAITING_PLAYER_SPIN" or Session.step == "WAITING_PLAYER_SPIN_2" then
                    sendInstant(MsgT("spin1"))
                    Session.lampsReady = true
                end
                CollectItems(db and db.x or 0, db and db.y or 0)
            end)
            hostSetupBusy = false
            if not okSetup then
                logMsg("`4Host setup error: `w" .. tostring(setupErr))
                if Session.active and not Session.onHold and Session.sessionToken == lampToken then
                    sendInstant(MsgT("spin1"))
                end
            end
        end)
        StartTimer(Session.sessionToken, Config.Opt.spinTime, function()
            DoTimeout()
        end)
    end)
end
HostAutoCollectLast = HostAutoCollectLast or 0
hostSetupBusy = false
function CollectFromDisplayBoxes()
    if not Session.active or Session.onHold or payoutBusy or deskBusy or hostSetupBusy then return false end
    local boxes = { Positions.displayBox }
    if Session.is2R then boxes[#boxes + 1] = Positions.displayBox2 end
    local collectedAny = false
    for _, db in ipairs(boxes) do
        local found = ObjectsNearBox(db)
        if #found > 0 then
            local betting = Session.step == "WAITING_BET" or Session.step == "COLLECTING"
            local token = Session.sessionToken
            if betting then
                MoveTo(db.x, db.y)
                WaitForLocalTile(db.x, db.y, 3000)
                if not Session.active or Session.sessionToken ~= token then return collectedAny end
                found = ObjectsNearBox(db)
            end
            for _, obj in ipairs(found) do
                pcall(SendPacketRaw, false, { type = 11, value = obj.oid, x = obj.x, y = obj.y })
            end
            local waiting, waited = found, 0
            while #waiting > 0 and waited < 1500 do
                if Sleep then Sleep(100) end
                waited = waited + 100
                local still = {}
                for _, o in ipairs(ObjectsNearBox(db)) do still[o.oid] = true end
                local left = {}
                for _, obj in ipairs(waiting) do
                    if still[obj.oid] then
                        left[#left + 1] = obj
                    else
                        collectedAny = true
                        if betting and Session.active then
                            if Session.step == "WAITING_BET" then BeginBetCollection() end
                            if Session.step == "COLLECTING" then
                                Session.betQuietRemaining = math.max(0, tonumber(Config.Opt.dExtraBet) or 3000)
                                table.insert(Session.accumulatedBets, { id = obj.itemid, amount = obj.amount })
                            end
                        end
                    end
                end
                waiting = left
            end
        end
    end
    return collectedAny
end
HostEvery(500, function()
        if Guard() and Session.active and not Session.onHold and not (payoutBusy or deskBusy or hostSetupBusy) then
            local now = Script.GetTime()
            if now - HostAutoCollectLast >= 1000 then
                HostAutoCollectLast = now
                CollectFromDisplayBoxes()
            end
        end
end)
function LampPunchWait() return tonumber(Config.Opt.dLampPunch) or 150 end
function LampGapWait() return tonumber(Config.Opt.dLampGap) or 350 end
function DeskLock()
    local g = 0
    while deskBusy and g < 100 do nap(100) g = g + 1 end
    if deskBusy then return false end
    deskBusy = true
    return true
end
function RunDesk()
    WaitPayout()
    if not DeskLock() then return end
    local ok, err = pcall(function()
        for _ = 1, 3 do
            local g, w1, w2 = Session.gateWant, Session.want1, Session.want2
            local needG = g ~= nil and lampValid(Positions.doorGate) and Session.gateOpen ~= g
            local need1 = w1 ~= nil and lampValid(Positions.lamp1) and Session.lamp1On ~= w1
            local need2 = w2 ~= nil and lampValid(Positions.lamp2) and Session.lamp2On ~= w2
            if not (needG or need1 or need2) then break end
            if needG then
                local gx, gy = Positions.doorGate.x, Positions.doorGate.y
                nap(150)
                PunchDirect(gx, gy)
                Session.gateOpen = g
                nap(350)
            end
            if need1 or need2 then AtDisplayBox() end
            if need1 then
                nap(LampPunchWait())
                PunchDirect(Positions.lamp1.x, Positions.lamp1.y)
                nap(LampGapWait())
                Session.lamp1On = w1
                Session.lamp1Live = w1
            end
            if need2 then
                nap(LampPunchWait())
                PunchDirect(Positions.lamp2.x, Positions.lamp2.y)
                nap(LampGapWait())
                Session.lamp2On = w2
                Session.lamp2Live = w2
            end
        end
    end)
    deskBusy = false
    if not ok then logMsg("`4Lamp error: `w" .. tostring(err)) end
end
function ForceGate()
    if not lampValid(Positions.doorGate) then return end
    if not DeskLock() then return end
    local ok, err = pcall(function()
        local gx, gy = Positions.doorGate.x, Positions.doorGate.y
        nap(150)
        PunchDirect(gx, gy)
        Session.gateOpen = not Session.gateOpen
        Session.gateWant = Session.gateOpen
        nap(300)
    end)
    deskBusy = false
    if not ok then logMsg("`4Gate error: `w" .. tostring(err)) end
end
function ToggleGate(open)
    if not lampValid(Positions.doorGate) then return end
    Session.gateWant = open and true or false
    HostThread(RunDesk)
end
function SetLamps(on1, on2)
    Session.want1, Session.want2 = on1, on2
    RunDesk()
end
function OpenLamps()
    SetLamps(true, Session.is2R and true or false)
end
function CloseLamps()
    Session.lampsReady = false
    Session.lamp1Live = false
    Session.lamp2Live = false
    SetLamps(false, false)
end
function OutcomeLamp1Only()
    CloseLamps()
end
function DoublePunch(pos)
    nap(LampPunchWait() + 200)
    PunchDirect(pos.x, pos.y)
    nap(LampGapWait() + 50)
    PunchDirect(pos.x, pos.y)
end
function ResetTieLamps()
    if not DeskLock() then return end
    local ok, err = pcall(function()
        AtDisplayBox()
        if lampValid(Positions.lamp1) then DoublePunch(Positions.lamp1) end
        if Session.is2R and lampValid(Positions.lamp2) then DoublePunch(Positions.lamp2) end
    end)
    deskBusy = false
    if not ok then logMsg("`4Lamp error: `w" .. tostring(err)) end
end
function CollectItems(x, y)
    HostThread(function()
        CollectFromDisplayBoxes()
    end)
end
function countItem(id)
    if not GetInventory then return 0 end
    for _, inv in pairs(GetInventory()) do
        if inv.id == id then return inv.amount or inv.count or 0 end
    end
    return 0
end
function getSlot(id)
    if not GetInventory then return nil end
    for _, inv in pairs(GetInventory()) do
        if inv.id == id then return inv.slot or inv.index or 0 end
    end
    return nil
end
function GetTotalWealth()
    return countItem(242) + (countItem(1796) * 100) + (countItem(7188) * 10000) + (countItem(11550) * 1000000)
end
function FormatLockAmount(wl)
    wl = math.max(0, math.floor(tonumber(wl) or 0))
    local black = math.floor(wl / 1000000); wl = wl % 1000000
    local bgl = math.floor(wl / 10000); wl = wl % 10000
    local dl = math.floor(wl / 100); wl = wl % 100
    local parts = {}
    if black > 0 then parts[#parts + 1] = black .. " Black" end
    if bgl > 0 then parts[#parts + 1] = bgl .. " BGL" end
    if dl > 0 then parts[#parts + 1] = dl .. " DL" end
    if wl > 0 or #parts == 0 then parts[#parts + 1] = wl .. " WL" end
    return table.concat(parts, " ")
end
function FormatWinMessage(amount)
    local template = tostring(Config.WinMessage or "`2You won %s!")
    local formatted = FormatLockAmount(amount)
    local out, count = template:gsub("%%d%s*WL", formatted, 1)
    if count == 0 then out, count = template:gsub("%%s", formatted, 1) end
    if count == 0 then out = template:gsub("%%d", tostring(math.floor(tonumber(amount) or 0)), 1) end
    return out
end
function FaceDropDirection()
    local dir = (Config.DropDirection or "right"):lower() == "left" and -1 or 1
    local me = GetLocal and GetLocal() or nil
    if me and me.pos and SendPacketRaw then
        local state = dir < 0 and 0x100 or 0
        pcall(SendPacketRaw, false, { type = 0, x = me.pos.x, y = me.pos.y, state = state })
    end
end
function dropItem(id, amt)
    FaceDropDirection()
    SendPacket(2, "action|dialog_return\ndialog_name|drop\nitem_drop|" .. id .. "|\nitem_count|" .. amt)
end
PHONE_TILE_ID = 3898
PHONE_NUMBER = "53785"
LOCK_IDS = { 242, 1796, 7188, 11550 }
LOCK_UNIT = { 1, 100, 10000, 1000000 }
convLock = false
phoneBusy = false
phoneWarned = false
function FindNearestPhone()
    local tiles = GetTiles and GetTiles() or nil
    if not tiles then return nil end
    local mx, my = GetMyPos()
    local best, bestD = nil, math.huge
    for _, tile in pairs(tiles) do
        if tile and tonumber(tile.fg) == PHONE_TILE_ID then
            local d = math.abs((tonumber(tile.x) or 0) - mx) + math.abs((tonumber(tile.y) or 0) - my)
            if d < bestD then best, bestD = tile, d end
        end
    end
    return best
end
function wait(ms) if Sleep then Sleep(ms) end end
function HostWait(ms)
    ms = tonumber(ms) or 0
    if ms > 0 and Sleep then Sleep(ms) end
end
function ApplyModfly()
    if Config.Opt.modfly and ChangeValue then
        pcall(ChangeValue, "[C] Modfly", Session.active and true or false)
    end
end
function lockCount(lv) return countItem(LOCK_IDS[lv]) end
function acquireConv()
    local guard = 0
    while convLock and guard < 200 do wait(100) guard = guard + 1 end
    convLock = true
end
function releaseConv() convLock = false end
function waitCount(lv, before, wantMore)
    for _ = 1, 30 do
        wait(150)
        local now = lockCount(lv)
        if (wantMore and now > before) or (not wantMore and now < before) then return true end
    end
    return false
end
function BreakOne(lv)
    if lv < 2 or lv > 4 or lockCount(lv) < 1 then return false end
    local before = lockCount(lv - 1)
    if lv == 4 then
        SendPacket(2, "action|dialog_return\ndialog_name|info_box\nbuttonClicked|make_bluegl")
    else
        SendPacketRaw(false, { type = 10, value = LOCK_IDS[lv] })
    end
    return waitCount(lv - 1, before, true)
end
function UpOne(lv)
    if lv < 1 or lv > 3 or lockCount(lv) < 100 then return false end
    local before = lockCount(lv + 1)
    if lv == 1 then
        SendPacketRaw(false, { type = 10, value = LOCK_IDS[1] })
    elseif lv == 2 then
        local tile = FindNearestPhone()
        local found = false
        if tile then
            phoneBusy = true
            SendPacket(2, "action|dialog_return\ndialog_name|telephone\nnum|" .. tostring(Config.Conv.phone or "53785") ..
                "|\nx|" .. tile.x .. "|\ny|" .. tile.y .. "|\nbuttonClicked|bglconvert")
            found = true
        end
        if not found then
            if not phoneWarned then
                phoneWarned = true
                logMsg("`4No Telephone in this world, cannot convert DL to BGL")
            end
            return false
        end
    else
        SendPacket(2, "action|dialog_return\ndialog_name|info_box\nbuttonClicked|make_bgl")
    end
    local ok = waitCount(lv + 1, before, true)
    phoneBusy = false
    return ok
end
AddHook("OnVariant", "HIDE_PHONE_DIALOG", function(var)
    if not Guard() then return false end
    if phoneBusy and Config.Conv.hidePhone and var and var[0] == "OnDialogRequest" and var[1] then
        local d = tostring(var[1]):lower()
        if d:find("telephone") or d:find("phone") then return true end
    end
    return false
end)
function EnsureFunds(needs)
    local function surplus(lv) return lockCount(lv) - (needs[lv] or 0) end
    for lv = 4, 1, -1 do
        local guard = 0
        while lockCount(lv) < (needs[lv] or 0) and guard < 10 do
            guard = guard + 1
            local src = nil
            for h = lv + 1, 4 do
                if surplus(h) >= 1 then
                    local allowed = Config.Conv.shatter
                    for l = lv + 1, h do
                        if not Config.Conv["sh" .. l] then allowed = false end
                    end
                    if allowed then src = h end
                    break
                end
            end
            if src then
                for l = src, lv + 1, -1 do
                    if not BreakOne(l) then return false end
                end
            elseif lv > 1 and surplus(lv - 1) >= 100 and Config.Conv["up" .. (lv - 1)] then
                if not UpOne(lv - 1) then return false end
            else
                return false
            end
        end
        if lockCount(lv) < (needs[lv] or 0) then return false end
    end
    return true
end
function ConvertRound()
    acquireConv()
    Session.convertTime = os.time()
    for lv = 3, 1, -1 do
        if Config.Conv["up" .. lv] then
            local times = tonumber(Config.Conv["n" .. lv]) or 3
            local keep = tonumber(Config.Conv["keep" .. lv]) or 0
            for _ = 1, times do
                if lockCount(lv) - keep < 100 then break end
                if not UpOne(lv) then break end
                Session.convertTime = os.time()
                wait(tonumber(Config.Conv.delay) or 300)
            end
        end
    end
    releaseConv()
end
function AutoConvertAfterBet()
    if Config.Conv.auto and Config.Conv.afterBet then ConvertRound() end
end
function QuickConvert()
    if not (Config.Conv.auto and Config.Conv.afterBet) or Session.quickConv then return end
    Session.quickConv = true
    HostThread(function()
        if Sleep then Sleep(250) end
        ConvertRound()
        Session.quickConv = false
    end)
end
function ShatterNow(lv)
    HostThread(function()
        acquireConv()
        local ok = BreakOne(lv)
        releaseConv()
        logMsg(ok and "`2Shattered 1 lock" or "`4Could not shatter (none left?)")
    end)
end
function ConvertNow(lv)
    HostThread(function()
        acquireConv()
        local ok = UpOne(lv)
        releaseConv()
        logMsg(ok and "`2Converted 100 locks" or "`4Could not convert (need 100 locks, and a telephone for DL)")
    end)
end
HostEvery(5000, function()
        if Config.Conv.auto and Config.Conv.idle and not convLock then
            local idle = (Session.step == "IDLE") and not Session.active and Session.playerName == nil
            if idle then ConvertRound() end
        end
end)
function RefundBet(items, reasonMsg)
    sendInstant(reasonMsg or MsgT("refund"))
    HostThread(function()
        if Positions.dropSpot and Positions.dropSpot.x ~= 0 and Positions.dropSpot.y ~= 0 then
            MoveTo(Positions.dropSpot.x, Positions.dropSpot.y)
            if Sleep then Sleep(150) end
        end
        local needs = { 0, 0, 0, 0 }
        local levelOf = { [242] = 1, [1796] = 2, [7188] = 3, [11550] = 4 }
        for _, item in pairs(items) do
            local lv = levelOf[item.id]
            if lv then needs[lv] = needs[lv] + item.amount end
        end
        acquireConv()
        local ready = EnsureFunds(needs)
        if not ready then
            releaseConv()
            ReturnToStandSpot()
            logMsg("`4Refund paused: could not safely restore the required locks. Check inventory/conversion settings.")
            AddHostLog("BUG", "Refund aborted because EnsureFunds could not restore the exact bet items")
            return
        end
        for _, item in pairs(items) do
            local rem = math.min(tonumber(item.amount) or 0, countItem(item.id))
            while rem > 0 do
                local cur = math.min(rem, 250)
                dropItem(item.id, cur)
                if Sleep then Sleep(300) end
                rem = rem - cur
            end
        end
        releaseConv()
        ReturnToStandSpot()
    end)
end
function DropPayout(val)
    HostThread(function()
        payoutBusy = true
        local okP, errP = pcall(function()
            if Positions.dropSpot and Positions.dropSpot.x ~= 0 and Positions.dropSpot.y ~= 0 then
                MoveTo(Positions.dropSpot.x, Positions.dropSpot.y)
                if Sleep then Sleep(150) end
            end
            local rem = val
            local needs = {}
            needs[4] = math.floor(rem / 1000000) rem = rem % 1000000
            needs[3] = math.floor(rem / 10000)   rem = rem % 10000
            needs[2] = math.floor(rem / 100)     rem = rem % 100
            needs[1] = rem
            acquireConv()
            local ready = EnsureFunds(needs)
            releaseConv()
            if not ready and BankWithdraw then
                local missingWL = math.max(0, val - GetTotalWealth())
                local bankNeed = math.ceil(missingWL / 10000)
                if bankNeed > 0 then
                    local beforeBGL = lockCount(3)
                    if BankWithdraw(bankNeed) and waitCount(3, beforeBGL, true) then
                        acquireConv()
                        ready = EnsureFunds(needs)
                        releaseConv()
                    end
                end
            end
            local function dropAmount(id, amount)
                while amount > 0 do
                    local c = math.min(amount, 250)
                    dropItem(id, c)
                    if Sleep then Sleep(300) end
                    amount = amount - c
                end
            end
            if ready then
                dropAmount(LOCK_IDS[4], needs[4])
                dropAmount(LOCK_IDS[3], needs[3])
                dropAmount(LOCK_IDS[2], needs[2])
                dropAmount(LOCK_IDS[1], needs[1])
            else
                logMsg("`4Payout blocked: exact funds are unavailable. Check inventory and bank balance.")
                AddHostLog("BUG", "Payout of " .. val .. " WL blocked; exact funds unavailable after bank withdrawal attempt")
            end
            ReturnToStandSpot()
        end)
        payoutBusy = false
        if not okP then logMsg("`4Payout error: `w" .. tostring(errP)) end
    end)
end
function DropNeeds(needs)
    HostThread(function()
        acquireConv()
        local ok = EnsureFunds(needs)
        releaseConv()
        if not ok then
            logMsg("`4Not enough locks to drop that")
            return
        end
        for lv = 4, 1, -1 do
            local n = needs[lv] or 0
            while n > 0 do
                local c = math.min(n, 250)
                dropItem(LOCK_IDS[lv], c)
                if Sleep then Sleep(300) end
                n = n - c
            end
        end
    end)
end
function SplitWL(v)
    local needs = {}
    needs[4] = math.floor(v / 1000000) v = v % 1000000
    needs[3] = math.floor(v / 10000)   v = v % 10000
    needs[2] = math.floor(v / 100)     v = v % 100
    needs[1] = v
    return needs
end
function PlaceDirect(x, y, id)
    if not x or not y or (x == 0 and y == 0) or not id or id == 0 then return end
    local me = GetLocal and GetLocal() or nil
    if me and me.pos and SendPacketRaw then
        SendPacketRaw(false, { type = 3, x = me.pos.x, y = me.pos.y, px = x, py = y, value = id, state = 16 })
    end
end
function TileFg(x, y)
    if GetTile then
        local t = GetTile(x, y)
        if t then return t.fg or 0 end
    end
    if GetTiles then
        for _, t in pairs(GetTiles()) do
            if t.x == x and t.y == y then return t.fg or 0 end
        end
    end
    return nil
end
function HeldItemId()
    local me = GetLocal and GetLocal() or nil
    if not me then return nil end
    for _, k in ipairs({ "hand", "item", "hand_item", "handItem", "held", "heldItem", "tool" }) do
        if type(me[k]) == "number" and me[k] > 0 then return me[k] end
    end
    return nil
end
function EnsureLamps()
    local L = Config.Lamp
    local id = tonumber(L.id) or 0
    if not L.auto or id <= 0 then return end
    if not DeskLock() then return end
    local ok, err = pcall(function()
        for _ = 1, 3 do
            local miss1 = lampValid(Positions.lamp1) and TileFg(Positions.lamp1.x, Positions.lamp1.y) == 0
            local miss2 = Session.is2R and lampValid(Positions.lamp2) and TileFg(Positions.lamp2.x, Positions.lamp2.y) == 0
            if not miss1 and not miss2 then break end
            AtDisplayBox()
            if miss1 then
                nap(LampPunchWait() + 50)
                PlaceDirect(Positions.lamp1.x, Positions.lamp1.y, id)
                Session.lamp1On = false
                Session.lamp1Live = false
                nap(LampGapWait() + 150)
                logMsg("`2Lamp 1 placed again")
            end
            if miss2 then
                nap(LampPunchWait() + 50)
                PlaceDirect(Positions.lamp2.x, Positions.lamp2.y, id)
                Session.lamp2On = false
                Session.lamp2Live = false
                nap(LampGapWait() + 150)
                logMsg("`2Lamp 2 placed again")
            end
        end
    end)
    deskBusy = false
    if not ok then logMsg("`4Lamp error: `w" .. tostring(err)) end
end
function InvSnapshot()
    local t = {}
    for _, it in pairs(GetInventory and GetInventory() or {}) do t[it.id] = it.amount end
    return t
end
CHAMP_SOON = true
function BuyAndUseChampagne()
    if CHAMP_SOON then return end
    if Session.champBusy then return end
    Session.champBusy = true
    HostThread(function()
        local C = Config.Champ
        acquireConv()
        local ok = EnsureFunds({ 0, tonumber(C.cost) or 10, 0, 0 })
        local phone = FindNearestPhone()
        local px, py = phone and phone.x, phone and phone.y
        if not ok then
            logMsg("`4Not enough DL for champagne")
        elseif not px then
            logMsg("`4No telephone in this world")
        else
            local before = InvSnapshot()
            phoneBusy = true
            SendPacket(2, "action|dialog_return\ndialog_name|telephone\nnum|" .. tostring(Config.Conv.phone or "53785") ..
                "|\nx|" .. px .. "|\ny|" .. py .. "|\nbuttonClicked|" .. tostring(C.button))
            wait(1500)
            phoneBusy = false
            local cid = tonumber(C.id) or 17062
            local have = InvSnapshot()[cid] or 0
            if have > (before[cid] or 0) then
                local me = GetLocal and GetLocal() or nil
                if me and me.pos and SendPacketRaw then
                    local tx, ty = math.floor(me.pos.x / 32), math.floor(me.pos.y / 32)
                    SendPacketRaw(false, { type = 3, x = me.pos.x, y = me.pos.y, px = tx, py = ty, value = cid, state = 16 })
                end
                wait(700)
                if (InvSnapshot()[cid] or 0) >= have then
                    SendPacketRaw(false, { type = 10, value = cid })
                end
                logMsg("`2Champagne used")
                AddHostLog("BUY", "Champagne bought and used `7(" .. tostring(C.cost) .. " DL)")
            else
                logMsg("`4Champagne did not arrive. Check the button name on the Champagne page")
            end
        end
        releaseConv()
        Session.champBusy = false
    end)
end
function KickPlayer(netid)
    if not netid then return end
    SendPacket(2, "action|dialog_return\ndialog_name|popup\nnetID|" .. tostring(netid) .. "|\nbuttonClicked|kick")
end
function BanPlayer(netid)
    if not netid then return end
    SendPacket(2, "action|dialog_return\ndialog_name|popup\nnetID|" .. tostring(netid) .. "|\nbuttonClicked|world_ban")
end
function PullPlayer(netid)
    if not netid then return end
    SendPacket(2, "action|dialog_return\ndialog_name|popup\nnetID|" .. tostring(netid) .. "|\nbuttonClicked|pull")
end
function BankDeposit(n)
    n = math.floor(tonumber(n) or 0)
    if n < 1 then return false end
    SendPacket(2, "action|dialog_return\ndialog_name|bank_deposit\nbgl_count|" .. n)
    return true
end
BankWithdraw = function(n)
    n = math.floor(tonumber(n) or 0)
    if n < 1 then return false end
    SendPacket(2, "action|dialog_return\ndialog_name|bank_withdraw\nbgl_count|" .. n)
    return true
end
local pause = 0
HostEvery(5000, function()
        local B = Config.Bank
        if pause > 0 then
            pause = pause - 5
        elseif B and (B.on or B.wdOn) and not convLock and Guard() then
            local safe = (not Session.active) or Session.step == "WAITING_BET"
            local low = math.floor(tonumber(B.wdBelow) or 0)
            local take = math.floor(tonumber(B.wdAmount) or 0)
            local nowHave = lockCount(3)
            local wouldDeposit = B.on and (nowHave + take) >= (tonumber(B.trigger) or 0)
            if B.wdOn and safe and take > 0 and nowHave < low and not wouldDeposit then
                acquireConv()
                local beforeWd = lockCount(3)
                if BankWithdraw(take) then
                    if waitCount(3, beforeWd, true) then
                        logMsg("`2Took `e" .. take .. " BGL `2out of the bank")
                        AddHostLog("BANK", "Withdrew `e" .. take .. " BGL `7(had " .. beforeWd .. ")")
                    else
                        logMsg("`4Bank withdraw did not go through. Trying again in 30 sec")
                        pause = 30
                    end
                end
                releaseConv()
            end
            local have = lockCount(3)
            local amount = math.floor(tonumber(B.amount) or 0)
            if B.on and safe and amount > 0 and have >= (tonumber(B.trigger) or 0) and have > 0 then
                acquireConv()
                local before = lockCount(3)
                local n = math.min(amount, before)
                if BankDeposit(n) then
                    if waitCount(3, before, false) then
                        logMsg("`2Banked `e" .. n .. " BGL")
                        AddHostLog("BANK", "Deposited `e" .. n .. " BGL `7(had " .. before .. ")")
                    else
                        logMsg("`4Bank deposit did not go through. Trying again in 30 sec")
                        pause = 30
                    end
                end
                releaseConv()
            end
        end
end)
SBRun = { count = 0 }
HostEvery(1000, function()
        local C = Config.SB
        if C and C.on and Guard() then
            local playing = Session.active or (Session.playerName ~= nil)
            if C.text == "" then
                C.on = false
                logMsg("`4Auto SB stopped: the message is empty")
            elseif os.time() >= (SBRun.nextAt or 0) and not (C.idleOnly and playing) then
                if SBRun.count >= C.total then
                    C.on = false
                    SaveConfigToFile()
                    logMsg("`2Auto SB finished `w[ " .. SBRun.count .. " / " .. C.total .. " ]")
                else
                    SendPacket(2, "action|input\n|text|/sb " .. C.text)
                    SBRun.count = SBRun.count + 1
                    logMsg("`5SB sent `w[ " .. SBRun.count .. " / " .. C.total .. " ]")
                    SBRun.nextAt = os.time() + C.delay
                end
            end
        end
end)
M = {}
SecArm = nil
function mResetBtn(name)
    return "add_button|btn_reset_sec|" .. (SecArm == name and "`4Click again to reset this page" or "`4Reset this page") .. "|noflags|0|\n"
end
function copyKeys(dst, src, keys)
    for _, k in ipairs(keys) do dst[k] = src[k] end
end
function copyAll(dst, src)
    for k, v in pairs(src) do dst[k] = v end
end
SECRESET = {
    temp_gameset_menu = { name = "Game Modes", show = "modes", reset = function()
        copyKeys(Config, BASE_DEFAULTS, { "EnableReme", "EnableQeme", "EnableLeme", "Enable1R", "Enable2R", "TriggerReme", "TriggerQeme", "TriggerLeme", "Trigger2R", "Trigger1R", "TriggerExit" })
        Config.Msg = Config.Msg or {}
        Config.Msg.exitok = MSG_DEFAULTS.exitok
    end },
    temp_limits_menu = { name = "Bet Limits", show = "bets", reset = function()
        copyKeys(Config, BASE_DEFAULTS, { "MinBet", "MaxBet" })
    end },
    temp_msgs_menu = { name = "Messages", show = "texts", reset = function()
        copyAll(Config.Msg, MSG_DEFAULTS)
        Config.Opt.talk = true
        copyKeys(Config, BASE_DEFAULTS, { "WinMessage", "LoseMessage", "DropBetMessage" })
    end },
    temp_timers_menu = { name = "Timers", show = "timers", reset = function()
        copyKeys(Config.Opt, OPT_DEFAULTS, { "betTime", "spinTime", "spin2Time", "respinTime", "rejoin", "warn10" })
        copyAll(Config.Opt, TIMER_PRESETS.normal)
    end },
    temp_rules_menu = { name = "Game Rules", show = "rules", reset = function()
        copyKeys(Config.Opt, OPT_DEFAULTS, { "ruleOutside", "ruleLemeOut", "ruleLamp", "ruleMulti", "ruleDropDuringSpin", "spinRange", "bubble", "fastWheel", "banFake" })
    end },
    temp_conv_menu = { name = "Lock Convert", show = "convert", reset = function() copyAll(Config.Conv, CONV_DEFAULTS) end },
    temp_bank_menu = { name = "Auto Bank", show = "bank", reset = function() copyAll(Config.Bank, BANK_DEFAULTS) end },
    temp_spam_menu = { name = "Auto Spam", show = "spam", reset = function()
        copyKeys(Config, BASE_DEFAULTS, { "SpamMessage", "AutoSpam", "SpamDelay", "SpamRainbow", "SpamRandomColor", "SpamIdleOnly" })
    end },
    temp_sb_menu = { name = "SB Sender", show = "sb", reset = function() copyAll(Config.SB, SB_DEFAULTS) end },
    temp_hostopts_menu = { name = "Host Options", show = "hostopts", reset = function()
        copyKeys(Config.Opt, OPT_DEFAULTS, { "kickShadow", "modfly" })
    end },
    temp_lamp_menu = { name = "Lamps", show = "lamp", reset = function() copyAll(Config.Lamp, LAMP_DEFAULTS) end },
}
ResetArm = nil
LastSec = nil
CalcState = { expr = "", wl = "", result = nil, err = nil }
function pad(text)
    local visible = text:gsub("`.", "")
    local n = 8 - #visible
    if n <= 0 then return text end
    local left = math.floor(n / 2)
    return string.rep(" ", left) .. text .. string.rep(" ", n - left)
end
C_TITLE, C_SEC = "`9", "`8"
function mHeader(title, icon)
    local t = title:gsub("`%w", "")
    return "add_label_with_icon|big|`4SHIFT `w// " .. t:upper() .. "|left|" .. icon .. "|\n" ..
        "add_spacer|small|\n"
end
function mDiscord()
    return "add_smalltext|`7" .. DISCORD_LINK .. "|\n"
end
function mFooter(kind)
    local f = "add_spacer|small|\n"
    local ids = { sec = "btn_back_sec", main = "btn_back_main", set = "btn_back_set" }
    if kind and ids[kind] then f = f .. "add_button|" .. ids[kind] .. "|`w<< " .. T("back") .. "|noflags|0|\n" end
    return f .. "add_button|btn_close_panel|`4X " .. T("close") .. "|noflags|0|\n" .. mDiscord()
end
function mGrid(items)
    local out = ""
    for _, it in ipairs(items) do
        out = out .. "add_label_with_icon_button|small|`w" .. it[2]:gsub("`%w", "") .. "|left|" .. it[3] .. "|" .. it[1] .. "|\n"
    end
    return out
end
PAGE_THEME = {
    temp_main_menu = { "`9", "`8" },
    temp_gameset_menu = { "`9", "`3" }, temp_limits_menu = { "`9", "`3" }, temp_pos_menu = { "`9", "`3" },
    temp_rules_menu = { "`9", "`3" }, temp_timers_menu = { "`9", "`3" }, temp_hostopts_menu = { "`9", "`3" },
    temp_conv_menu = { "`2", "`e" }, temp_bank_menu = { "`2", "`e" }, temp_drop_menu = { "`2", "`e" }, temp_calc_menu = { "`2", "`e" },
    temp_spam_menu = { "`b", "`p" }, temp_sb_menu = { "`b", "`p" }, temp_lamp_menu = { "`b", "`p" }, temp_msgs_menu = { "`b", "`p" },
    temp_logs_menu = { "`3", "`8" }, temp_sublog_menu = { "`3", "`8" },
    temp_ctrl_menu = { "`8", "`2" },
    temp_set_menu = { "`c", "`b" }, temp_prof_menu = { "`c", "`b" }, temp_backup_menu = { "`c", "`b" }, temp_lang_menu = { "`c", "`b" },
    temp_cmd_menu = { "`e", "`5" }, temp_help_menu = { "`e", "`5" },
    temp_dev_menu = { "`4", "`e" }, temp_devbugs_menu = { "`4", "`e" },
}
function mSend(body, name, theme)
    local look = "set_default_color|`o\nset_bg_color|18,12,16,235|\nset_border_color|200,30,60,255|\n"
    SendVariantList({ [0] = "OnDialogRequest", [1] = look .. body .. "end_dialog|" .. name .. "|||\n" })
end
function mCheck(id, label, on)
    return "add_checkbox|" .. id .. "|" .. label .. "|" .. (on and "1" or "0") .. "|\n"
end
function mInput(id, label, value, len)
    return "add_text_input|" .. id .. "|" .. label .. "|" .. tostring(value or "") .. "|" .. (len or 40) .. "|\n"
end
function mLine(cmd, text)
    return "add_smalltext|`3" .. cmd .. "  `7" .. text .. "|\n"
end
function mNote(text)
    return "add_smalltext|`7" .. text .. "|\n"
end
function mSection(title, icon, items)
    local themes = { setup = { "`9", "`3" }, locks = { "`2", "`e" }, auto = { "`b", "`p" }, tools = { "`5", "`9" } }
    local key = (icon == 758 and "setup") or (icon == 11550 and "locks") or (icon == 3898 and "auto") or "tools"
    mSend(mHeader("`w" .. title, icon) .. mGrid(items) .. mFooter("main"), "temp_sec_menu", themes[key])
end
function M.main()
    local me = GetLocal and GetLocal() or nil
    local name = me and cleanText(me.name or "Host") or "Host"
    local uid = me and (me.userid or me.userID) or "?"
    local pl = HostLogs.totalProfitLoss
    local status
    if Session.active then
        status = "`2" .. T("playing") .. ": `w" .. cleanText(Session.playerName or "?") .. (Session.onHold and " `4(" .. T("paused") .. ")" or "")
    else
        status = "`2" .. T("ready")
    end
    local tiles = {
        { "btn_sec_setup", T("setup"), 758 }, { "btn_sec_auto", T("auto"), 3898 },
        { "btn_sec_locks", T("locks"), 11550 }, { "btn_sec_tools", T("tools"), 112 },
        { "btn_nav_logs", T("logs"), 112 }, { "btn_nav_ctrl", T("controls"), 18 },
        { "btn_nav_set", T("settings"), 32 }, { "btn_nav_cmd", T("commands"), 20 },
        { "btn_nav_help", T("info"), 20 },
    }
    if IsDev() then tiles[#tiles + 1] = { "btn_nav_dev", "Dev Menu", 32 } end
    local body =
        mHeader("Host Desk", 242) ..
        "add_smalltext|" .. status .. "|\n" ..
        "add_smalltext|`7Net `w" .. (pl >= 0 and "`2+" or "`4") .. pl .. " WL   `7W/L `2" .. HostLogs.totalWins ..
            "`7/`4" .. HostLogs.totalLosses .. "   `7Rounds `w" .. HostLogs.totalGames .. "|\n" ..
        "add_spacer|small|\n" ..
        mGrid(tiles) ..
        "add_spacer|small|\n" ..
        "add_button|btn_close_panel|`4X " .. T("close") .. "|noflags|0|\n" ..
        mDiscord()
    mSend(body, "temp_main_menu")
end
function M.setup()
    mSection(T("setup"), 758, {
        { "btn_nav_gameset", "`w" .. T("modes"),    758 },
        { "btn_nav_limits",  "`w" .. T("bets"),     242 },
        { "btn_nav_pos",     "`w" .. T("spots"),    6 },
        { "btn_nav_msgs",    "`w" .. T("messages"), 20 },
        { "btn_nav_timers",  "`w" .. T("timers"),   112 },
        { "btn_nav_rules",   "`w" .. T("rules"),    4 },
        { "btn_nav_hostopts", "`w" .. T("hostopts"), 18 },
    })
end
function M.locks()
    mSection(T("locks"), 11550, {
        { "btn_nav_conv", "`w" .. T("convert"), 11550 },
        { "btn_nav_bank", "`w" .. T("bank"),    7188 },
        { "btn_nav_drop", "`w" .. T("drop"),    242 },
    })
end
function M.auto()
    mSection(T("auto"), 3898, {
        { "btn_nav_spam",  "`w" .. T("spam"),  3898 },
        { "btn_nav_sb",    "`w" .. T("sb"),    2480 },
        { "btn_nav_lamp",  "`w" .. T("lamp"),  32 },
        { "btn_nav_champ", "`4" .. T("champ") .. " [SOON]", tonumber(Config.Champ.id) or 17062 },
    })
end
function M.tools()
    mSection(T("tools"), 112, {
        { "btn_nav_calc", "`w" .. T("calc"), 112 },
    })
end
function M.logs()
    local body =
        mHeader("`w" .. T("logs"), 112) ..
        "add_smalltext|`w" .. T("games") .. " `6" .. HostLogs.totalGames .. "   `w" .. T("wins") .. " `2" .. HostLogs.totalWins ..
            "   `w" .. T("losses") .. " `4" .. HostLogs.totalLosses .. "|\n" ..
        "add_spacer|small|\n" ..
        mGrid({
            { "view_log_all",     "`wAll Logs",  112 },
            { "view_log_bet",     "`wBet Logs",  242 },
            { "view_log_spin",    "`wSpin Logs", 758 },
            { "view_log_win",     "`2Win Logs",  1796 },
            { "view_log_loss",    "`4Loss Logs", 4 },
            { "view_log_timeout", "`eTimeouts",  6 },
            { "view_log_exit",    "`9Exit Logs", 18 },
            { "view_log_bank",    "`bBank Logs", 7188 },
        }) ..
        "add_spacer|small|\n" ..
        "add_button|btn_clear_logs|`4Clear logs|noflags|0|\n" ..
        mFooter("main")
    mSend(body, "temp_logs_menu")
end
function M.sublog(filterType)
    local logText, count = "", 0
    for _, entry in ipairs(HostLogs.entries) do
        if (filterType == "ALL" and entry.type ~= "BUG") or entry.type == filterType then
            logText = logText .. "add_smalltext|" .. entry.text .. "|\n"
            count = count + 1
        end
    end
    local extra = ""
    if filterType == "TIMEOUT" then extra = "add_smalltext|`wTotal timeouts: `e" .. HostLogs.totalTimeouts .. "|\n" end
    if filterType == "BUG" then extra = "add_smalltext|`wTotal bugs: `4" .. HostLogs.totalBugs .. "|\n" end
    if count == 0 then logText = mNote("Nothing here yet") end
    local body =
        mHeader("`w" .. filterType .. " (" .. count .. ")", 112) ..
        extra .. logText ..
        "add_spacer|small|\n" ..
        "add_button|btn_back_logs|`w" .. T("back") .. "|noflags|0|\n" ..
        "add_button|btn_close_panel|`4" .. T("close") .. "|noflags|0|\n" ..
        mDiscord()
    mSend(body, "temp_sublog_menu")
end
function M.modes()
    local body =
        mHeader("`w" .. T("modes"), 758) ..
        mCheck("chk_reme", "`wReme", Config.EnableReme) ..
        mInput("trig_reme", "Reme word", Config.TriggerReme or "!reme", 20) ..
        mCheck("chk_qeme", "`wQeme", Config.EnableQeme) ..
        mInput("trig_qeme", "Qeme word", Config.TriggerQeme or "!qeme", 20) ..
        mCheck("chk_leme", "`wLeme", Config.EnableLeme) ..
        mInput("trig_leme", "Leme word", Config.TriggerLeme or "!leme", 20) ..
        mCheck("chk_1r", "`w1 Room", Config.Enable1R ~= false) ..
        mCheck("chk_2r", "`w2 Rooms", Config.Enable2R) ..
        mInput("trig_2r", "2R word", Config.Trigger2R or "!2r", 20) ..
        mInput("trig_1r", "1R word", Config.Trigger1R or "!1r", 20) ..
        mInput("drop_direction", "Drop direction (left/right)", Config.DropDirection or "right", 10) ..
        "add_spacer|small|\n" ..
        "add_label_with_icon|small|`8Player exit|left|758|\n" ..
        mInput("mode_exit_cmd", "Exit command", Config.TriggerExit or "!exit", 20) ..
        "add_spacer|small|\n" ..
        "add_button|btn_save_gameset|`2" .. T("save") .. "|noflags|0|\n" ..
        mResetBtn("temp_gameset_menu") ..
        mFooter("sec")
    mSend(body, "temp_gameset_menu")
end
function posLine(label, cmd, pos)
    local set = pos and (pos.x ~= 0 or pos.y ~= 0)
    return "add_smalltext|" .. (set and "`2" or "`4") .. label .. "  `7" .. cmd .. "  `w" ..
        (set and (pos.x .. ", " .. pos.y) or "not set") .. "|\n"
end
function M.spots()
    local body =
        mHeader("`w" .. T("spots"), 6) ..
        posLine("Host wheel 1", "/wheel1", Positions.hostWheel1) ..
        posLine("Host wheel 2", "/wheel2", Positions.hostWheel2) ..
        posLine("Host wheel 3", "/wheel3", Positions.hostWheel3) ..
        posLine("Host wheel 4", "/wheel4", Positions.hostWheel4) ..
        posLine("Host wheel 5", "/wheel5", Positions.hostWheel5) ..
        posLine("Display box 1", "/displaybox", Positions.displayBox) ..
        posLine("Display box 2", "/displaybox2", Positions.displayBox2) ..
        posLine("Stand spot", "/standspot", Positions.standSpot) ..
        posLine("Pull spot", "/pullspot", Positions.pullSpot) ..
        posLine("Drop spot", "/dropspot", Positions.dropSpot) ..
        posLine("Lamp 1", "/lamp1", Positions.lamp1) ..
        posLine("Lamp 2 (2R)", "/lamp2", Positions.lamp2) ..
        posLine("Gate", "/dgate", Positions.doorGate) ..
        mFooter("sec")
    mSend(body, "temp_pos_menu")
end
function M.bets()
    local body =
        mHeader("`w" .. T("bets"), 242) ..
        mInput("input_min_bet", "Min bet", Config.MinBet or 1, 10) ..
        mInput("input_max_bet", "Max bet", Config.MaxBet or 0, 10) ..
        "add_spacer|small|\n" ..
        "add_button|btn_save_limits|`2" .. T("save") .. "|noflags|0|\n" ..
        mResetBtn("temp_limits_menu") ..
        mFooter("sec")
    mSend(body, "temp_limits_menu")
end
function M.texts()
    local body =
        mHeader(T("messages"), 20) ..
        mCheck("chk_talk", "`wSay messages while hosting", Config.Opt.talk) ..
        mNote("Leave a message empty to turn only that one off") ..
        "add_label_with_icon|small|`8Game|left|758|\n" ..
        mInput("input_win_msg", "Win (%d = WL)", Config.WinMessage, 60) ..
        mInput("input_lose_msg", "Lose", Config.LoseMessage, 60) ..
        mInput("input_drop_msg", "Drop bet (%s = mode)", Config.DropBetMessage, 60) ..
        "add_spacer|small|\n" ..
        "add_label_with_icon|small|`8Other|left|20|\n"
    for _, it in ipairs(MSG_ORDER) do
        body = body .. mInput("m_" .. it[1], it[2], Config.Msg[it[1]], 120)
    end
    body = body ..
        "add_spacer|small|\n" ..
        "add_button|btn_save_msgs|`2" .. T("save") .. "|noflags|0|\n" ..
        mResetBtn("temp_msgs_menu") ..
        mFooter("sec")
    mSend(body, "temp_msgs_menu")
end
function M.timers()
    local O = Config.Opt
    local lowDelays = false
    for k, m in pairs(TIMER_MINS) do
        if (tonumber(O[k]) or 0) < m then lowDelays = true end
    end
    local cur = CurrentPreset()
    local function presetBtn(id, key, label)
        local on = (cur == key)
        return "add_button|" .. id .. "|" .. (on and "`2" or "`w") .. label .. (on and "  [ON]" or "") .. "|noflags|0|\n"
    end
    local body =
        mHeader(T("timers"), 112) ..
        "add_label_with_icon|small|" .. C_SEC .. "Timeouts (sec)|left|6|\n" ..
        mInput("opt_bet", "No bet dropped", O.betTime, 3) ..
        mInput("opt_spin", "No spin, wheel 1", O.spinTime, 3) ..
        mInput("opt_spin2", "No spin, wheel 2", O.spin2Time, 3) ..
        mInput("opt_respin", "No spin after reset", O.respinTime, 3) ..
        mInput("opt_rejoin", "Left, no return", O.rejoin, 3) ..
        mCheck("chk_opt_warn", "`w10 second warning", O.warn10) ..
        "add_spacer|small|\n" ..
        "add_label_with_icon|small|" .. C_SEC .. "Delays (ms)|left|112|\n" ..
        "add_smalltext|`wEach box is the wait between two steps.|\n" ..
        "add_smalltext|`7Order: bet collected, extra-bet window, lamp, spin text, spin, host spin, result, next bet|\n" ..
        "add_textbox|`4Delays that are too low can cause bugs.|\n" ..
        (lowDelays and "add_textbox|`4Some delays are below the safe minimum.|\n" or "") ..
        "add_smalltext|`wPreset: " .. (cur and ("`2" .. PRESET_NAMES[cur]) or "`7Custom") .. "|\n" ..
        presetBtn("btn_pre_fast", "fast", "Fast") ..
        presetBtn("btn_pre_norm", "normal", "Normal") ..
        "add_spacer|small|\n" ..
        mInput("opt_dcollect", "Bet collected > lamp opens", O.dCollect, 5) ..
        mInput("opt_dextrabet", "Extra time for drop", O.dExtraBet, 5) ..
        mInput("opt_dlamp", "Lamp on > spin text", O.dLamp, 5) ..
        mInput("opt_dhost", "Player spins > host spins", O.dHostSpin, 5) ..
        mInput("opt_dresult", "Host spins > result", O.dResult, 5) ..
        mInput("opt_dnext", "Result > bets open", O.dNext, 5) ..
        mInput("opt_ddrop", "Bets open > Drop Bet text", O.dDrop, 5) ..
        mInput("opt_dreset", "Game ends > lamp closes", O.dReset, 5) ..
        "add_label_with_icon|small|" .. C_SEC .. "Lamps (ms)|left|112|\n" ..
        mInput("opt_dlpunch", "Wait before each punch", O.dLampPunch, 5) ..
        mInput("opt_dlgap", "Wait after each punch", O.dLampGap, 5) ..
        "add_label_with_icon|small|" .. C_SEC .. "Messages (ms)|left|20|\n" ..
        mInput("opt_dmsg", "Wait before every message", O.dMsg, 5) ..
        "add_spacer|small|\n" ..
        "add_button|btn_save_timers|`2" .. T("save") .. "|noflags|0|\n" ..
        mResetBtn("temp_timers_menu") ..
        mFooter("sec")
    mSend(body, "temp_timers_menu")
end
function M.rules()
    local O = Config.Opt
    local body =
        mHeader("`w" .. T("rules"), 4) ..
        mCheck("chk_rule_out", "`wSpin outside the wheel area", O.ruleOutside) ..
        mCheck("chk_rule_leme", "`wLeme can spin outside the wheel area", O.ruleLemeOut) ..
        mCheck("chk_rule_lamp", "`wSpin before the lamp is on", O.ruleLamp) ..
        mCheck("chk_rule_multi", "`wDouble spin (1R) / triple spin (2R)", O.ruleMulti) ..
        mCheck("chk_rule_drop_spin", "`wDrop after bet", O.ruleDropDuringSpin) ..
        mCheck("chk_opt_bubble", "`wShow the result in the chat bubble", O.bubble) ..
        mCheck("chk_opt_fast", "`wFast wheel", O.fastWheel) ..
        mCheck("chk_opt_ban", "`wBan fake spinners (off = kick)", O.banFake) ..
        "add_spacer|small|\n" ..
        "add_button|btn_save_rules|`2" .. T("save") .. "|noflags|0|\n" ..
        mResetBtn("temp_rules_menu") ..
        mFooter("sec")
    mSend(body, "temp_rules_menu")
end
function M.convert()
    local C = Config.Conv
    local body =
        mHeader("`w" .. T("convert"), 11550) ..
        "add_smalltext|`wWL `9" .. countItem(242) .. "  `wDL `1" .. countItem(1796) ..
            "  `wBGL `e" .. countItem(7188) .. "  `wBlack `b" .. countItem(11550) .. "|\n" ..
        "add_label_with_icon|small|`2Convert now (100 into 1)|left|11550|\n" ..
        mGrid({
            { "btn_up1",      "`2WL to DL",     1796 },
            { "btn_up2",      "`2DL to BGL",    7188 },
            { "btn_up3",      "`2BGL to Black", 11550 },
            { "btn_conv_now", "`2Convert All",  11550 },
        }) ..
        "add_label_with_icon|small|`4Shatter now (1 into 100)|left|7188|\n" ..
        mGrid({
            { "btn_sh2", "`4DL to WL",     242 },
            { "btn_sh3", "`4BGL to DL",    1796 },
            { "btn_sh4", "`4Black to BGL", 7188 },
        }) ..
        "add_label_with_icon|small|`2Auto convert|left|1796|\n" ..
        mCheck("chk_c_auto", "`w" .. T("on"), C.auto) ..
        mCheck("chk_c_bet", "`wRight after a bet is collected", C.afterBet) ..
        mCheck("chk_c_idle", "`wAlso when no game", C.idle) ..
        mCheck("chk_c_up1", "`wWL to DL", C.up1) ..
        mInput("in_n1", "Times", C.n1, 3) ..
        mInput("in_keep1", "Keep WL", C.keep1, 6) ..
        mCheck("chk_c_up2", "`wDL to BGL", C.up2) ..
        mInput("in_n2", "Times", C.n2, 3) ..
        mInput("in_keep2", "Keep DL", C.keep2, 6) ..
        mCheck("chk_c_up3", "`wBGL to Black", C.up3) ..
        mInput("in_n3", "Times", C.n3, 3) ..
        mInput("in_keep3", "Keep BGL", C.keep3, 6) ..
        mInput("in_delay", "Wait between (ms)", C.delay, 5) ..
        "add_label_with_icon|small|`4Auto shatter (for payouts)|left|7188|\n" ..
        mCheck("chk_c_sh", "`w" .. T("on"), C.shatter) ..
        mCheck("chk_c_sh2", "`wDL to WL", C.sh2) ..
        mCheck("chk_c_sh3", "`wBGL to DL", C.sh3) ..
        mCheck("chk_c_sh4", "`wBlack to BGL", C.sh4) ..
        "add_label_with_icon|small|`8Telephone|left|3898|\n" ..
        mInput("in_phone", "Number", C.phone, 10) ..
        mCheck("chk_c_hide", "`wHide phone menu", C.hidePhone) ..
        "add_spacer|small|\n" ..
        "add_button|btn_save_conv|`2" .. T("save") .. "|noflags|0|\n" ..
        mResetBtn("temp_conv_menu") ..
        mFooter("sec")
    mSend(body, "temp_conv_menu")
end
function M.bank()
    local B = Config.Bank
    local body =
        mHeader("`w" .. T("bank"), 7188) ..
        "add_smalltext|`wBGL `e" .. countItem(7188) .. "   " .. (B.on and "`2ON" or "`4OFF") .. "|\n" ..
        mCheck("chk_bank_on", "`w" .. T("on"), B.on) ..
        mInput("bank_trigger", "When I have (BGL)", B.trigger, 6) ..
        mInput("bank_amount", "Put in bank (BGL)", B.amount, 6) ..
        mCheck("chk_bank_wd", "`wAuto withdraw", B.wdOn) ..
        mInput("bank_wdbelow", "When I have less than (BGL)", B.wdBelow, 6) ..
        mInput("bank_wdamount", "Take out of bank (BGL)", B.wdAmount, 6) ..
        "add_button|btn_bank_save|`2" .. T("save") .. "|noflags|0|\n" ..
        "add_spacer|small|\n" ..
        mInput("bank_manual", "Amount (BGL)", B.manual, 6) ..
        mGrid({
            { "btn_bank_dep", "`2Deposit BGL",  7188 },
            { "btn_bank_wd",  "`4Withdraw BGL", 7188 },
        }) ..
        mResetBtn("temp_bank_menu") ..
        mFooter("sec")
    mSend(body, "temp_bank_menu")
end
function M.drop()
    local body =
        mHeader("`w" .. T("drop"), 242) ..
        mInput("drop_amt", "Amount", CalcState.drop or "1", 9) ..
        mGrid({
            { "btn_drop_w",  "`wDrop WL",     242 },
            { "btn_drop_d",  "`wDrop DL",     1796 },
            { "btn_drop_b",  "`wDrop BGL",    7188 },
            { "btn_drop_bl", "`wDrop Black",  11550 },
            { "btn_drop_c",  "`wCustom WL",   242 },
        }) ..
        mFooter("sec")
    mSend(body, "temp_drop_menu")
end
function M.spam()
    local body =
        mHeader("`w" .. T("spam"), 3898) ..
        mInput("input_spam_msg", "Message", Config.SpamMessage, 40) ..
        mInput("input_spam_delay", "Every (sec)", Config.SpamDelay or 10, 5) ..
        mCheck("chk_rainbow", "`wRainbow letters", Config.SpamRainbow) ..
        mCheck("chk_random", "`wRandom color", Config.SpamRandomColor) ..
        mCheck("chk_idle_only", "`wOnly when no game", Config.SpamIdleOnly) ..
        "add_spacer|small|\n" ..
        "add_button|btn_toggle_spam|" .. (Config.AutoSpam and "`4" .. T("stop") or "`2" .. T("start")) .. "|noflags|0|\n" ..
        "add_button|btn_save_spam|`2" .. T("save") .. "|noflags|0|\n" ..
        mResetBtn("temp_spam_menu") ..
        mFooter("sec")
    mSend(body, "temp_spam_menu")
end
function M.sb()
    local C = Config.SB
    local state = C.on and ("`2Running `w[ " .. SBRun.count .. " / " .. C.total .. " ]") or "`4Stopped"
    local body =
        mHeader("`w" .. T("sb"), 2480) ..
        "add_smalltext|" .. state .. "|\n" ..
        mInput("sb_text", "Message", C.text, 100) ..
        mInput("sb_total", "How many SBs", C.total, 4) ..
        mInput("sb_delay", "Wait between (sec)", C.delay, 4) ..
        mCheck("chk_sb_idle", "`wOnly when no game", C.idleOnly) ..
        "add_spacer|small|\n" ..
        "add_button|btn_sb_toggle|" .. (C.on and "`4" .. T("stop") or "`2" .. T("start")) .. "|noflags|0|\n" ..
        "add_button|btn_sb_save|`2" .. T("save") .. "|noflags|0|\n" ..
        mResetBtn("temp_sb_menu") ..
        mFooter("sec")
    mSend(body, "temp_sb_menu")
end
function M.lamp()
    local L = Config.Lamp
    local body =
        mHeader("`w" .. T("lamp"), 32) ..
        mCheck("chk_lamp_auto", "`w" .. T("on"), L.auto) ..
        mInput("lamp_id", "Lamp item ID", L.id, 6) ..
        "add_spacer|small|\n" ..
        "add_button|btn_lamp_save|`2" .. T("save") .. "|noflags|0|\n" ..
        "add_button|btn_lamp_place|`wPlace lamps now|noflags|0|\n" ..
        "add_button|btn_lamp_read|`wRead IDs (hand and lamps)|noflags|0|\n" ..
        mResetBtn("temp_lamp_menu") ..
        mFooter("sec")
    mSend(body, "temp_lamp_menu")
end
function M.champ()
    local C = Config.Champ
    local body =
        mHeader("`w" .. T("champ"), tonumber(C.id) or 17062) ..
        mCheck("chk_champ_on", "`w" .. T("on"), C.on) ..
        mInput("champ_min", "Big bet from (BGL)", C.minBGL, 5) ..
        mInput("champ_cost", "Price (DL)", C.cost, 4) ..
        mInput("champ_id", "Item ID", C.id, 6) ..
        mInput("champ_btn", "Telephone button name", C.button, 30) ..
        "add_spacer|small|\n" ..
        "add_button|btn_champ_save|`2" .. T("save") .. "|noflags|0|\n" ..
        "add_button|btn_champ_test|`wTest buy|noflags|0|\n" ..
        mFooter("sec")
    mSend(body, "temp_champ_menu")
end
function BreakText(v)
    v = math.floor(v)
    local b = SplitWL(v)
    return "`b" .. b[4] .. " Black  `e" .. b[3] .. " BGL  `1" .. b[2] .. " DL  `9" .. b[1] .. " WL"
end
function CalcEval(expr)
    expr = tostring(expr or ""):gsub("%s+", "")
    if expr == "" then return nil, "Type something to calculate" end
    if expr:find("[^%d%.%+%-%*/%(%)]") then return nil, "Use only numbers and + - * / ( )" end
    local compile = loadstring or load
    local chunk = compile("return " .. expr)
    if not chunk then return nil, "That does not add up" end
    local ok, res = pcall(chunk)
    if not ok or type(res) ~= "number" or res ~= res or res == math.huge or res == -math.huge then
        return nil, "That does not add up"
    end
    return res
end
function M.calc()
    local lines = ""
    if CalcState.err then
        lines = "add_smalltext|`4" .. CalcState.err .. "|\n"
    elseif CalcState.result then
        lines = "add_smalltext|`wResult: `2" .. CalcState.result .. "|\n"
        if CalcState.result >= 0 then
            lines = lines .. "add_smalltext|`w= " .. BreakText(CalcState.result) .. "|\n"
        end
    end
    local body =
        mHeader("`w" .. T("calc"), 112) ..
        mInput("calc_expr", "Calculate", CalcState.expr, 60) ..
        "add_button|btn_calc_go|`2Calculate|noflags|0|\n" ..
        lines ..
        mFooter("sec")
    mSend(body, "temp_calc_menu")
end
function M.backup()
    local body =
        mHeader("`wBackup code", 112) ..
        "add_smalltext|`7Copy your code and keep it. Paste it below to restore|\n" ..
        mInput("backup_code", "Your code", BackupCode(), 6000) ..
        "add_spacer|small|\n" ..
        mInput("backup_paste", "Paste a code", "", 6000) ..
        "add_button|btn_import|`2Import|noflags|0|\n" ..
        "add_button|btn_backup_refresh|`wRefresh code|noflags|0|\n" ..
        mFooter("set")
    mSend(body, "temp_backup_menu")
end
function M.dev()
    if not IsDev() then return end
    local O, st = Config.Opt, Session
    local function spot(w) return (w and (w.x ~= 0 or w.y ~= 0)) and (w.x .. "," .. w.y) or "none" end
    local body =
        mHeader("Dev Menu", 32) ..
        "add_smalltext|`wStep `b" .. tostring(st.step) .. "  `wMode `b" .. tostring(st.mode) .. (st.is2R and " 2R" or " 1R") .. "  `wSpins `b" .. tostring(st.spinCount or 0) .. "|\n" ..
        "add_smalltext|`wLamps on `b" .. tostring(st.lamp1On) .. "/" .. tostring(st.lamp2On) .. "  `wlive `b" .. tostring(st.lamp1Live) .. "/" .. tostring(st.lamp2Live) .. "  `wGate `b" .. tostring(st.gateOpen) .. "|\n" ..
        "add_smalltext|`wForced `b" .. tostring(st.forced) .. "  `wReady `b" .. tostring(st.lampsReady) .. "  `wPayout `b" .. tostring(payoutBusy) .. "|\n" ..
        "add_smalltext|`wWheel spots `b" .. spot(Positions.playerWheel1) .. "  " .. spot(Positions.playerWheel2) .. "|\n" ..
        "add_spacer|small|\n" ..
        mCheck("chk_dev_debug", "`wDebug logs in the console", O.debug) ..
        mInput("dev_range", "Wheel range (tiles)", O.spinRange, 2) ..
        "add_button|btn_dev_save|`2Save|noflags|0|\n" ..
        mGrid({
            { "btn_dev_bugs",    "`4Bug Logs",   32 },
            { "btn_dev_dump",    "`bDump State", 112 },
            { "btn_dev_lampon",  "`2Lamps On",   32 },
            { "btn_dev_lampoff", "`4Lamps Off",  32 },
            { "btn_dev_gate",    "`eToggle Gate", 6 },
            { "btn_dev_stop",    "`4Stop Game",  18 },
        }) ..
        mFooter("main")
    mSend(body, "temp_dev_menu")
end
function M.devbugs()
    if not IsDev() then return end
    local list, count = "", 0
    for _, entry in ipairs(HostLogs.entries) do
        if entry.type == "BUG" then
            list = list .. "add_smalltext|" .. entry.text .. "|\n"
            count = count + 1
        end
    end
    if count == 0 then list = "add_smalltext|`7Nothing here yet|\n" end
    local body =
        mHeader("Bug Logs (" .. count .. ")", 32) ..
        list ..
        "add_spacer|small|\n" ..
        "add_button|btn_clear_bugs|`4Clear bug logs|noflags|0|\n" ..
        "add_button|btn_back_dev|`wBack|noflags|0|\n" ..
        "add_button|btn_close_panel|`4Close|noflags|0|\n"
    mSend(body, "temp_devbugs_menu")
end
function M.profiles()
    local act = ProfileActive()
    local body =
        mHeader(T("presets"), 112) ..
        "add_smalltext|`wEach preset keeps all your settings (not spots or logs).|\n" ..
        "add_spacer|small|\n"
    for i = 1, 3 do
        local pr = Config.Prof[i]
        body = body ..
            "add_label_with_icon|small|" .. C_SEC .. "Preset " .. i .. (act == i and "  `2[ON]" or "") .. "|left|112|\n" ..
            mInput("prof_name" .. i, "Name", pr.name, 16) ..
            (pr.data ~= "" and ("add_button|btn_prof_load" .. i .. "|`2Load " .. pr.name .. "|noflags|0|\n") or "add_smalltext|`7Empty|\n") ..
            "add_button|btn_prof_save" .. i .. "|`wSave my settings here|noflags|0|\n" ..
            "add_spacer|small|\n"
    end
    body = body .. mFooter("set")
    mSend(body, "temp_prof_menu")
end
function M.hostopts()
    local O = Config.Opt
    local body =
        mHeader(T("hostopts"), 18) ..
        mCheck("chk_ho_shadow", "`wKick shadows (same name as the player)", O.kickShadow) ..
        mCheck("chk_ho_modfly", "`wModfly while a player plays", O.modfly) ..
        "add_spacer|small|\n" ..
        "add_button|btn_save_hostopts|`2" .. T("save") .. "|noflags|0|\n" ..
        mResetBtn("temp_hostopts_menu") ..
        mFooter("sec")
    mSend(body, "temp_hostopts_menu")
end
function M.settings()
    local O = Config.Opt
    local body =
        mHeader(T("settings"), 32) ..
        "add_smalltext|" .. (SaveInfo.status or "`7Not saved yet") .. "|\n" ..
        mInput("opt_tag", "Console tag  [ Host ]", O.tag, 15) ..
        mInput("opt_auto", "Autosave logs every (sec, 0 = off)", O.autosave, 4) ..
        "add_spacer|small|\n" ..
        "add_button|btn_nav_prof|`9" .. T("presets") .. "|noflags|0|\n" ..
        "add_button|btn_nav_lang|`w" .. T("language") .. ": " .. tostring(O.lang) .. "|noflags|0|\n" ..
        "add_button|btn_save_all|`2" .. T("save") .. " now|noflags|0|\n" ..
        "add_button|btn_reload|`eReload from file|noflags|0|\n" ..
        "add_button|btn_reset_set|" .. (ResetArm == "set" and "`4Click again: reset settings" or "`4Reset settings") .. "|noflags|0|\n" ..
        "add_button|btn_reset_all|" .. (ResetArm == "all" and "`4Click again: reset EVERYTHING" or "`4Reset everything") .. "|noflags|0|\n" ..
        mFooter("main")
    mSend(body, "temp_set_menu")
end
function M.lang()
    local body =
        mHeader("`w" .. T("language"), 20) ..
        mCheck("chk_lang_msgs", "`wAlso change the host messages", true) ..
        mNote("Arabic and Vietnamese use Latin letters (the game font has no other scripts)")
    for _, lg in ipairs(LANG_LIST) do
        body = body .. "add_button|btn_lang_" .. lg[1] .. "|" .. ((Config.Opt.lang == lg[1]) and "`2" or "`w") .. lg[2] .. "|noflags|0|\n"
    end
    body = body .. mFooter("set")
    mSend(body, "temp_lang_menu")
end
function M.commands()
    local body =
        mHeader("`w" .. T("commands"), 20) ..
        "add_label_with_icon|small|`8General|left|32|\n" ..
        mLine("/ahmenu", "open the panel") ..
        mLine("/commands", "this list") ..
        mLine("/hold  /continue", "pause / resume the game") ..
        mLine("/stop", "end the game and kick the player") ..
        mLine("/gate", "open or close the gate by hand") ..
        mLine("/id", "show the item ID in your hand and on the lamp spots") ..
        mLine("/resetconfig", "reset settings and spots") ..
        "add_label_with_icon|small|`8Drop locks|left|242|\n" ..
        mLine("/dw 100", "drop 100 WL") ..
        mLine("/dd 5", "drop 5 DL") ..
        mLine("/ahdb", "toggle automatic bank deposits/withdrawals") ..
        mLine("/depo 2", "deposit 2 BGL into bank") ..
        mLine("/wd 2", "withdraw 2 BGL from bank") ..
        mLine("/exitmsg text", "set !exit reply; blank clears it") ..
        mLine("/db 2", "drop 2 BGL") ..
        mLine("/dbl 1", "drop 1 Black GL") ..
        mLine("/dcw 10500", "drop 10500 WL as 1 BGL + 5 DL") ..
        "add_label_with_icon|small|`8Bets|left|242|\n" ..
        mLine("/min 10", "minimum bet") ..
        mLine("/max 500", "maximum bet (0 = no limit)") ..
        "add_label_with_icon|small|`8Modes|left|758|\n" ..
        mLine("/enablereme  /disablereme", "Reme on / off") ..
        mLine("/enableqeme  /disableqeme", "Qeme on / off") ..
        mLine("/enableleme  /disableleme", "Leme on / off") ..
        mLine("/enable2r  /disable2r", "2R on / off") .. mLine("Game Modes > 1 Room enabled", "Disable 1R") ..
        mLine("/reme word", "change the Reme word (also /qeme /leme /2r /1r)") ..
        "add_label_with_icon|small|`8Messages|left|20|\n" ..
        mLine("/winmsg text", "win message") ..
        mLine("/losemsg text", "lose message") ..
        mLine("/dropbetmsg text", "drop bet message") ..
        "add_label_with_icon|small|`8Spam|left|3898|\n" ..
        mLine("/enablespam  /disablespam", "spam on / off") ..
        mLine("/spammsg text", "spam message") ..
        mLine("/spamtimer 10", "seconds between spam") ..
        mFooter("main")
    mSend(body, "temp_cmd_menu")
end
function M.help()
    local body =
        mHeader("`w" .. T("info"), 20) ..
        "add_label_with_icon|small|`21. Setup|left|6|\n" ..
        mNote("Game Setup > Spot Setup: stand on each spot and type its command") ..
        mNote("Wheels, display box, drop spot, lamps and gate") ..
        "add_label_with_icon|small|`22. Playing|left|758|\n" ..
        mNote("Player types " .. (Config.TriggerReme or "!reme") .. ", " .. (Config.TriggerQeme or "!qeme") .. " or " .. (Config.TriggerLeme or "!leme")) ..
        mNote("Then drops a bet and spins. " .. (Config.Trigger2R or "!2r") .. " = 2 rooms, " .. (Config.Trigger1R or "!1r") .. " = 1 room") ..
        mNote((Config.TriggerExit or "!exit") .. " kicks the player, only before a bet is dropped") ..
        "add_label_with_icon|small|`23. Locks|left|11550|\n" ..
        mNote("Convert runs right after a bet is collected, biggest locks first") ..
        mNote("Shatter breaks a bigger lock when a payout needs smaller ones") ..
        mNote("Auto Bank saves BGL when you reach your amount") ..
        "add_label_with_icon|small|`24. Rules|left|4|\n" ..
        mNote("Spin outside the area, before the lamp, or twice (3 times in 2R) = lose") ..
        mFooter("main")
    mSend(body, "temp_help_menu")
end
function M.control()
    local state = "`7No game running"
    if Session.active then state = Session.onHold and "`4Game paused" or "`2Game running" end
    local body =
        mHeader("`w" .. T("controls"), 18) ..
        "add_smalltext|" .. state .. "|\n" ..
        "add_spacer|small|\n" ..
        "add_button|btn_hold_game|`ePause|noflags|0|\n" ..
        "add_button|btn_continue_game|`2Resume|noflags|0|\n" ..
        "add_button|btn_stop_game|`4Stop game (kicks the player)|noflags|0|\n" ..
        mFooter("main")
    mSend(body, "temp_ctrl_menu")
end
function ShowMainTempMenu() M.main() end
function ShowCommandsHelpMenu() M.commands() end
function CalcReme(n)
    if n == 0 then return 10 end
    if n == 10 then return 1 end
    local sum = math.floor(n / 10) + (n % 10)
    if sum == 10 then return 10 end
    return sum % 10
end
function CalcQeme(n)
    if n == 0 then return 1 end
    if n == 10 or n == 20 or n == 30 then return 10 end
    local val = n % 10
    if val == 0 then val = 10 end
    return val
end
function CalcLeme(n, isPlayer)
    local sum = math.floor(n / 10) + (n % 10)
    local score = sum
    if sum == 0 or sum == 10 then score = 10
    elseif sum == 1 or sum == 11 then score = 9.5
    end
    if isPlayer then
        if score == 2 or score == 9 then return -1 end
        return score
    end
    if score == 2 then return -1 end
    if score == 10 or score == 9.5 then return 11 end
    return score
end
function GetScore(mode, num, isPlayer)
    if mode == "reme" or mode == "2r" then return CalcReme(num)
    elseif mode == "qeme" then return CalcQeme(num)
    elseif mode == "leme" then return CalcLeme(num, isPlayer) end
    return CalcReme(num)
end
function ScoreText(score)
    if score == 9.5 then return "1" end
    return tostring(score)
end
function RoomMult(mode, score)
    if score == nil or score == -1 then return 0 end
    if mode == "leme" then
        if score == 10 then return 4 end
        if score == 9.5 then return 3 end
        return 2
    end
    if score == 10 then return 3 end
    return 2
end
function FullReset()
    Session.active = false
    Session.onHold = false
    Session.is2R = false
    Session.step = "IDLE"
    Session.playerNetId = nil
    Session.playerUserId = nil
    Session.playerName = nil
    Session.hostSpin = nil
    Session.playerSpin1 = nil
    Session.playerSpin2 = nil
    Session.betAmount = 0
    Session.rawBetItems = {}
    Session.sessionToken = Session.sessionToken + 1
    Session.accumulatedBets = {}
    Session.collectingWindow = false
    Session.lampsReady = false
    Session.lamp1Live = false
    Session.lamp2Live = false
    Session.spinCount = 0
    Session.forced = false
    Session.wheelUsed = {}
    HostThread(function()
        pcall(HostWait, Config.Opt.dReset)
        if not Session.active then Session.gateWant = false end
        if not (Session.active and Session.lampsReady) then
            Session.want1, Session.want2 = false, false
        end
        local okD, errD = pcall(RunDesk)
        if not okD then logMsg("`4Reset error: `w" .. tostring(errD)) end
        pcall(ApplyModfly)
    end)
end
function ResetRoundPreserveGame()
    Session.hostSpin = nil
    Session.playerSpin1 = nil
    Session.playerSpin2 = nil
    Session.sessionToken = Session.sessionToken + 1
    Session.accumulatedBets = {}
    Session.collectingWindow = false
    Session.spinCount = 0
    Session.forced = false
    Session.wheelUsed = {}
end
function StartTimer(token, duration, callback)
    local elapsed = 0
    local t = { ms = 1000, at = Script.GetTime() + 1000 }
    t.f = function()
        if not Session.active or Session.onHold or Session.sessionToken ~= token then t.done = true; return end
        elapsed = elapsed + 1
        if Config.Opt.warn10 and duration > 10 and elapsed == duration - 10 then sendInstant(MsgT("warn10")) end
        if elapsed < duration then return end
        t.done = true
        local okC, errC = pcall(callback)
        if not okC then
            logMsg("`4Timer error: `w" .. tostring(errC))
            if Session.active and Session.sessionToken == token then pcall(FullReset) end
        end
    end
    hostTimers[#hostTimers + 1] = t
end
function BetReport()
    local function at(p) return p and p.x ~= 0 and (p.x .. "," .. p.y) or "NOT SET" end
    local mx, my = GetMyPos()
    local seen = {}
    for _, obj in pairs(ReadWorldObjects() or {}) do
        local id, _, _, _, tx, ty = ObjectDetails(obj)
        if id and LOCK_ITEM_IDS[id] and #seen < 6 then seen[#seen + 1] = id .. " at " .. tx .. "," .. ty end
    end
    LogToConsole("`4No bet read. `wBox1 " .. at(Positions.displayBox) .. "  Box2 " .. at(Positions.displayBox2) .. "  Host " .. mx .. "," .. my)
    LogToConsole("`4Locks on floor: `w" .. (#seen > 0 and table.concat(seen, " | ") or "none"))
end
function DoTimeout(why)
    if not Session.active then return end
    if Session.step == "WAITING_BET" then pcall(BetReport) end
    if Session.step == "WAITING_PLAYER_SPIN" or Session.step == "WAITING_PLAYER_SPIN_2" then
        ForceLose(why or "did not spin in time", "lose", false, true)
        return
    end
    local name = cleanText(Session.playerName or "?")
    local netid = Session.playerNetId
    local what = why
    if not what then
        if Session.step == "WAITING_BET" then what = "did not drop a bet"
        elseif Session.step == "WAITING_PLAYER_SPIN_2" then what = "did not spin the 2nd wheel"
        else what = "did not spin in time" end
    end
    FullReset()
    local ok, err = pcall(function()
        if netid then KickPlayer(netid) end
        HostLogs.totalTimeouts = HostLogs.totalTimeouts + 1
        AddHostLog("TIMEOUT", "`w" .. name .. " " .. what .. " `7(kicked)")
        sendInstant(MsgT("timeout"))
    end)
    if not ok then logMsg("`4Timeout error (host already reset): `w" .. tostring(err)) end
end
function LogGame(kind, payout, detail)
    local name = cleanText(Session.playerName or "?")
    local mode = (Session.mode or "?"):upper() .. (Session.is2R and " 2R" or " 1R")
    local bet = math.floor(Session.betAmount or 0)
    payout = math.floor(payout or 0)
    if kind == "WIN" then
        AddHostLog("WIN", "`w" .. name .. " won `2" .. FormatLockAmount(payout) .. " `7(bet " .. FormatLockAmount(bet) .. ", host -" .. FormatLockAmount(math.max(0, payout - bet)) .. ") `w" .. mode .. " `7" .. (detail or ""))
    else
        AddHostLog("LOSS", "`w" .. name .. " lost `4" .. FormatLockAmount(bet) .. " `7(host +" .. FormatLockAmount(bet) .. ") `w" .. mode .. " `7" .. (detail or ""))
    end
end
function ForceLose(reason, msgKey, stopGame, pullBack)
    if not Session.active or Session.forced then return end
    Session.forced = true
    Session.sessionToken = Session.sessionToken + 1
    Session.step = "EVALUATING"
    local token = Session.sessionToken
    HostLogs.totalGames = HostLogs.totalGames + 1
    HostLogs.totalLosses = HostLogs.totalLosses + 1
    HostLogs.totalProfitLoss = HostLogs.totalProfitLoss + (Session.betAmount or 0)
    LogGame("LOSS", 0, reason)
    HostThread(function()
        CloseLamps()
        if msgKey == "lose" then sendInstant(Config.LoseMessage) else sendInstant(MsgT(msgKey)) end
        HostWait(stopGame and 1000 or Config.Opt.dNext)
        if stopGame then
            if Session.active and Session.sessionToken == token then
                AddHostLog("EXIT", cleanText(Session.playerName or "?") .. " game stopped (" .. tostring(reason) .. ")")
                FullReset()
                sendInstant(MsgT("stopped"))
            end
            return
        end
        if Session.active and Session.sessionToken == token then
            ResetRoundPreserveGame()
            Session.step = "WAITING_BET"
            ReturnToStandSpot()
            sendInstant(Config.DropBetMessage:format(Session.mode:upper() .. " " .. (Session.is2R and "2R" or "1R")), Config.Opt.dDrop)
            StartTimer(Session.sessionToken, Config.Opt.betTime, function()
                DoTimeout()
            end)
        end
    end)
end
function ToTile(v)
    v = tonumber(v) or 0
    if v > 200 then return math.floor(v / 32) end
    return math.floor(v)
end
function PlayerTile(netid, name)
    if not GetPlayerList then return nil end
    for _, pl in pairs(GetPlayerList()) do
        if pl and ((netid and pl.netid == netid) or SameName(pl.name, name)) then
            if pl.pos then return ToTile(pl.pos.x), ToTile(pl.pos.y) end
            if pl.pos_x and pl.pos_y then return ToTile(pl.pos_x), ToTile(pl.pos_y) end
            return nil
        end
    end
    return nil
end
function SpunOutside()
    local w1, w2 = Positions.playerWheel1, Positions.playerWheel2
    local has1, has2 = lampValid(w1), lampValid(w2)
    local expectedWheel = 1
    if Session.is2R and (tonumber(Session.spinCount) or 0) >= 2 then
        expectedWheel = 2
    end
    local expected = expectedWheel == 1 and w1 or w2
    local expectedValid = expectedWheel == 1 and has1 or has2
    if not expectedValid then
        DevLog("outside check: expected player wheel " .. expectedWheel .. " is not configured; check skipped")
        return false
    end
    local px, py = PlayerTile(Session.playerNetId, Session.playerName)
    if not px then
        DevLog("outside check: player position unknown, skipped")
        return false
    end
    local r = tonumber(Config.Opt.spinRange) or 6
    local insideExpected = math.abs(px - expected.x) <= r and math.abs(py - expected.y) <= r
    local n1 = has1 and math.abs(px - w1.x) <= r and math.abs(py - w1.y) <= r or false
    local n2 = has2 and math.abs(py - w2.y) <= r and math.abs(px - w2.x) <= r or false
    DevLog("outside check: player " .. px .. "," .. py .. " range " .. r ..
        " expected wheel " .. expectedWheel .. " inside " .. tostring(insideExpected) ..
        " wheel1 " .. tostring(n1) .. " wheel2 " .. tostring(n2))
    if insideExpected and Session.is2R then
        Session.wheelUsed = Session.wheelUsed or {}
        Session.wheelUsed[expectedWheel] = true
    end
    return not insideExpected
end
function IsPlayerSpin(clean, netid)
    if Session.playerNetId and netid and tonumber(netid) == tonumber(Session.playerNetId) then
        return true
    end
    local who = tostring(clean or ""):match("^%s*(.-)%s+spun the wheel")
    if who and who ~= "" and Session.playerName and SameName(who, Session.playerName) then
        return true
    end
    return false
end
function SpinAllowed(n)
    if Session.lampsReady then return true end
    local live = (Session.lamp1Live and 1 or 0) + (Session.lamp2Live and 1 or 0)
    return live >= (tonumber(n) or 1)
end
function CheckSpinRules()
    local O = Config.Opt
    Session.spinCount = (Session.spinCount or 0) + 1
    local maxSpins = Session.is2R and 2 or 1
    if O.ruleMulti and Session.spinCount > maxSpins then
        ForceLose(Session.is2R and "triple spin" or "double spin", Session.is2R and "spintriple" or "spindouble")
        return true
    end
    if O.ruleLamp and not SpinAllowed(Session.spinCount) then
        ForceLose("spun before the lamp", "spinearly")
        return true
    end
    if O.ruleOutside and not (Session.mode == "leme" and O.ruleLemeOut) and SpunOutside() then
        DevLog("outside spin: player loses this round (outside rule enabled)")
        ForceLose("spun outside the wheel area", "spinout", false, true)
        return true
    end
    return false
end
function ForcePull(netid)
    if not Session.active then return false end
    local id = Session.playerNetId or netid
    if not id then return false end
    local pullAtSpot = PullPlayerAtSpot
    local pulled = false
    if type(pullAtSpot) == "function" then
        local ok, result = pcall(pullAtSpot, id)
        pulled = ok and result == true
    end
    if not pulled and Session.active then
        pcall(PullPlayer, id)
        if Sleep then Sleep(350) end
    end
    if Sleep then Sleep(500) end
    if Session.active and not Session.onHold then
        ReturnToStandSpot()
    end
    return pulled
end
function StopGame()
    local netid = Session.playerNetId
    if Session.active and netid then
        AddHostLog("EXIT", cleanText(Session.playerName or "?") .. " was kicked (stop)")
        KickPlayer(netid)
    end
    FullReset()
end
function StartSession(mode, netid, name, is2RMode)
    Session.active = true
    ApplyModfly()
    Session.onHold = false
    Session.mode = mode
    Session.is2R = is2RMode
    Session.playerNetId = netid
    Session.playerUserId = PlayerUserIdByNetId(netid)
    Session.playerName = name
    Session.step = "WAITING_BET"
    if Session.is2R then
        ToggleGate(true)
    else
        ToggleGate(false)
    end
    local currentToken = Session.sessionToken
    HostThread(function()
        ReturnToStandSpot()
        if Sleep then Sleep(100) end
        if Session.playerNetId then
            ForcePull(Session.playerNetId)
        end
    end)
    local modeTag = mode:upper() .. " " .. (Session.is2R and "2R" or "1R")
    sendInstant(Config.DropBetMessage:format(modeTag), Config.Opt.dDrop)
    StartTimer(currentToken, Config.Opt.betTime, function()
        DoTimeout()
    end)
end
local lastKey, since = nil, os.time()
HostEvery(2000, function()
        pcall(function()
            if not Session.active or Session.onHold then lastKey = nil return end
            local key = tostring(Session.step) .. ":" .. tostring(Session.sessionToken)
            if key ~= lastKey then lastKey = key since = os.time() return end
            local O = Config.Opt
            local limit = math.max(tonumber(O.betTime) or 30, tonumber(O.spinTime) or 60,
                tonumber(O.spin2Time) or 60, tonumber(O.respinTime) or 60, tonumber(O.rejoin) or 60) + 45
            if os.time() - since > limit then
                AddHostLog("TIMEOUT", cleanText(Session.playerName or "?") .. " game stuck at " .. tostring(Session.step) .. " (auto-reset)")
                FullReset()
                sendInstant(MsgT("stopped"))
                lastKey = nil
            end
        end)
end)
HostEvery(1000, function()
        if os.time() >= (SpamNextAt or 0) and Config.AutoSpam and Config.SpamMessage ~= "" then
            local isPlaying = Session.active or (Session.playerName ~= nil)
            if not (Config.SpamIdleOnly and isPlaying) then
                local finalMsg = Config.SpamMessage
                if Config.SpamRainbow then
                    local coloredStr = ""
                    for i = 1, #finalMsg do
                        local char = finalMsg:sub(i, i)
                        if char ~= " " then
                            local randColor = colorList[math.random(#colorList)]
                            coloredStr = coloredStr .. randColor .. char
                        else
                            coloredStr = coloredStr .. " "
                        end
                    end
                    finalMsg = coloredStr
                elseif Config.SpamRandomColor then
                    local randColor = colorList[math.random(#colorList)]
                    finalMsg = randColor .. finalMsg
                end
                sendInstant(finalMsg)
                SpamNextAt = os.time() + (Config.SpamDelay or 10)
            end
        end
end)
function SpinHostWheelWithRetry(initialToken)
    HostThread(function()
        for attempt = 1, 3 do
            if not Session.active or Session.sessionToken ~= initialToken or Session.step ~= "WAITING_HOST_SPIN" then return end
            local hw = GetRandomHostWheel()
            if hw.x == 0 or hw.y == 0 then
                logMsg("`4Set /wheel1 and /wheel2 before using automatic spins")
                return
            end
            MoveTo(hw.x, hw.y)
            if not Config.Opt.fastWheel and Sleep then Sleep(200) end
            PunchDirect(hw.x, hw.y)
            for _ = 1, 30 do
                if Sleep then Sleep(100) end
                if not Session.active or Session.sessionToken ~= initialToken or Session.step ~= "WAITING_HOST_SPIN" then return end
            end
        end
        if Session.active and Session.sessionToken == initialToken and Session.step == "WAITING_HOST_SPIN" then
            ReturnToStandSpot()
            AddHostLog("BUG", "Host wheel spin was not detected after 3 attempts")
            logMsg("`4Could not confirm wheel spin after 3 attempts")
        end
    end)
end
function ParseBet(v)
    local num, unit = tostring(v):lower():match("^%s*(%d+%.?%d*)%s*(%a*)%s*$")
    local size = ({ [""] = 1, wl = 1, dl = 100, bgl = 10000, bgls = 10000, dls = 100, wls = 1 })[unit or "?"]
    if not num or not size then return nil end
    return math.floor(tonumber(num) * size)
end
function BetText(wl)
    local parts, left = {}, math.floor(tonumber(wl) or 0)
    for _, u in ipairs({ { 10000, "BGL" }, { 100, "DL" }, { 1, "WL" } }) do
        local n = left // u[1]
        if n > 0 then parts[#parts + 1] = n .. " " .. u[2]; left = left - n * u[1] end
    end
    return #parts > 0 and table.concat(parts, " ") or "0 WL"
end
HelpNextAt = 0
function HelpReply(low)
    local p = (Config.TriggerReme or "!reme"):match("^%p+") or "!"
    local isHelp, isRules = low:find(p .. "help", 1, true), low:find(p .. "rules", 1, true)
    if not isHelp and not isRules then return false end
    if os.time() < HelpNextAt then return true end
    HelpNextAt = os.time() + 8
    local limits = "Min bet " .. BetText(Config.MinBet or 1) .. ", max " .. ((Config.MaxBet or 0) > 0 and BetText(Config.MaxBet) or "none")
    local lines
    if isHelp then
        lines = { "Play: " .. p .. "reme " .. p .. "qeme " .. p .. "leme (add " .. p .. "2r), " .. p .. "exit",
            "Rules: " .. p .. "rules reme/qeme/leme/2r. TIE = LOSE. " .. limits }
    elseif low:find("rules%s+reme") then
        lines = { "REME: add both digits, use last digit. 0, 19, 28 = 10 and pays x3. 10 counts as 1.",
            "Higher wins x2. TIE = LOSE. " .. limits }
    elseif low:find("rules%s+qeme") then
        lines = { "QEME: last digit counts. 10, 20, 30 = 10 and pays x3. 0 counts as 1.",
            "Higher wins x2. TIE = LOSE. " .. limits }
    elseif low:find("rules%s+leme") then
        lines = { "LEME: add digits, last digit. Player 2 or 9 = LOSE. 1 pays x3, 0 pays x4, else x2.",
            "Host 0 or 1 = host wins. Host 2 loses, host 9 normal. TIE = LOSE. " .. limits }
    elseif low:find("rules%s+2r") then
        lines = { "2 ROOMS: two spins vs one host spin. A tie loses that room. Win both = paid.",
            "Win one room: spin again, unless it was x3/x4 (pays half of that). " .. limits }
    else
        lines = { "Type " .. p .. "rules reme, qeme, leme or 2r. TIE = LOSE. " .. limits }
    end
    for i, line in ipairs(lines) do sendInstant(line, i > 1 and 1200 or 0) end
    return true
end
AddHook("OnVariant", "REME_CHAT_HOOK", function(var)
    if not Guard() then return false end
    if not var or not var[0] then return false end
    if var[0] == "OnTalkBubble" then
        local netid = tonumber(var[1])
        local msg = var[2] or ""
        if RecentHostMsg(msg) then return false end
        local lowMsg = string.lower(msg)
        local mine = GetLocal and GetLocal()
        if mine and netid == mine.netid then return false end
        if HelpReply((lowMsg:gsub("`.", ""))) then return false end
        local playerName = "Player"
        if netid and GetPlayerList then
            for _, p in pairs(GetPlayerList()) do
                if p and p.netid == netid then
                    playerName = cleanText(p.name)
                    break
                end
            end
        end
        local bubblePlayer = nil
        if netid and GetPlayerList then
            for _, p in pairs(GetPlayerList()) do
                if p and tonumber(p.netid) == netid then bubblePlayer = p break end
            end
        end
        if Session.active and Session.playerName and bubblePlayer and PlayerMatchesSession(bubblePlayer) then
            if Session.playerNetId ~= netid then Session.playerNetId = netid end
        elseif Session.active and Session.playerName and SameName(playerName, Session.playerName) and not Session.playerUserId then
            Session.playerNetId = netid
        end
        local isPlayerTurn = Session.active and (netid == Session.playerNetId or (bubblePlayer and PlayerMatchesSession(bubblePlayer)) or (not Session.playerUserId and SameName(playerName, Session.playerName)))
        local exitCommand = (Config.TriggerExit or "!exit"):lower()
        if exitCommand ~= "" and lowMsg:find(exitCommand, 1, true) then
            if isPlayerTurn then
                if Session.step == "WAITING_BET" then
                    local exitId = Session.playerNetId
                    AddHostLog("EXIT", cleanText(Session.playerName or "?") .. " used " .. exitCommand .. " (kicked)")
                    if exitId then KickPlayer(exitId) end
                    FullReset()
                    sendInstant(MsgT("exitok"))
                    return true
                else
                    sendInstant(MsgT("noexit"))
                    return false
                end
            end
            return false
        end
        if not isPlayerTurn or Session.step == "WAITING_BET" or not Session.active then
            local quiet = Session.active and not isPlayerTurn
            local trig1R = (Config.Trigger1R or "!1r"):lower()
            if lowMsg:find(trig1R, 1, true) then
                if Config.Enable1R == false then if not quiet then sendInstant(MsgT("modeoff", "1R")) end return false end
                if Session.active and isPlayerTurn then
                    local was2R = Session.is2R
                    Session.is2R = false
                    HostThread(function()
                        if was2R and Session.playerNetId then
                            PullPlayer(Session.playerNetId)
                            if Sleep then Sleep(800) end
                        end
                        ToggleGate(false)
                    end)
                    sendInstant(MsgT("to1r"))
                    return true
                elseif not Session.active then
                    Session.is2R = false
                    sendInstant(MsgT("def1r"))
                    return true
                end
            end
            local trigReme = (Config.TriggerReme or "!reme"):lower()
            local trigQeme = (Config.TriggerQeme or "!qeme"):lower()
            local trigLeme = (Config.TriggerLeme or "!leme"):lower()
            local trig2R = (Config.Trigger2R or "!2r"):lower()
            local detectedMode = nil
            if lowMsg:find(trigReme, 1, true) then detectedMode = "reme"
            elseif lowMsg:find(trigQeme, 1, true) then detectedMode = "qeme"
            elseif lowMsg:find(trigLeme, 1, true) then detectedMode = "leme" end
            local has2R = lowMsg:find(trig2R, 1, true) ~= nil
            if not has2R and detectedMode then
                local bare = trig2R:gsub("^[^%w]+", "")
                if bare ~= "" then
                    local pat = "%f[%w]" .. bare:gsub("%W", "%%%0") .. "%f[%W]"
                    has2R = lowMsg:find(pat) ~= nil
                end
            end
            if has2R and not detectedMode then
                if Session.active and isPlayerTurn then
                    if not Config.Enable2R then sendInstant(MsgT("off2r")) return false end
                    Session.is2R = true
                    ToggleGate(true)
                    local modeTag = Session.mode:upper() .. " 2R"
                    sendInstant(MsgT("switched", modeTag))
                    return true
                else
                    if not quiet then sendInstant(MsgT("need2r")) end
                    return false
                end
            end
            if detectedMode then
                if detectedMode == "reme" and not Config.EnableReme then if not quiet then sendInstant(MsgT("modeoff", "Reme")) end return false end
                if detectedMode == "qeme" and not Config.EnableQeme then if not quiet then sendInstant(MsgT("modeoff", "Qeme")) end return false end
                if detectedMode == "leme" and not Config.EnableLeme then if not quiet then sendInstant(MsgT("modeoff", "Leme")) end return false end
                local targetMode = detectedMode
                local want2R = false
                if has2R then
                    if Config.Enable2R then want2R = true elseif not quiet then sendInstant(MsgT("off2r")) end
                end
                if not want2R and Config.Enable1R == false then if not quiet then sendInstant(MsgT("modeoff", "1R")) end return false end
                if not Session.active then
                    StartSession(targetMode, netid, playerName, want2R)
                    return true
                else
                    if Session.step == "WAITING_BET" and isPlayerTurn then
                        Session.mode = targetMode
                        if want2R then
                            Session.is2R = true
                            ToggleGate(true)
                        end
                        local modeTag = targetMode:upper() .. (Session.is2R and " 2R" or " 1R")
                        sendInstant(MsgT("switched", modeTag))
                        local pullId = Session.playerNetId or netid
                        HostThread(function() ForcePull(pullId) end)
                        return true
                    end
                end
                return false
            end
        end
    end
    return false
end)
AddHook("OnVariant", "REME_ENGINE_HOOK", function(var)
    if not var or not var[0] then return false end
    if not Guard() then return false end
    if var[0] == "OnConsoleMessage" then
        local text = var[1]
        if text then
            local cleanTxt = cleanText(text)
            if Session.active and Session.playerName then
                local targetName = cleanText(Session.playerName):lower()
                if ContainsName(cleanTxt, Session.playerName) and cleanTxt:find("<", 1, true) and (cleanTxt:find("left,", 1, true) or cleanTxt:find("entered,", 1, true)) then
                    if cleanTxt:find("left,") then
                        AddHostLog("EXIT", cleanText(Session.playerName or "?") .. " left the world")
                        if Session.step == "WAITING_BET" then
                            FullReset()
                            sendInstant(MsgT("left"))
                            return false
                        end
                        sendInstant(MsgT("leftactive", tonumber(Config.Opt.rejoin) or 60))
                        local token = Session.sessionToken
                        HostThread(function()
                            if Sleep then Sleep((tonumber(Config.Opt.rejoin) or 60) * 1000) end
                            if Session.active and Session.sessionToken == token then
                                AddHostLog("TIMEOUT", cleanText(Session.playerName or "?") .. " did not come back (auto-lose)")
                                sendInstant(MsgT("failreturn"))
                                FullReset()
                            end
                        end)
                        return false
                    elseif cleanTxt:find("entered,") then
                        sendInstant(MsgT("rejoin"))
                        if GetPlayerList then
                            for _, p in pairs(GetPlayerList()) do
                                if p and PlayerMatchesSession(p) then
                                    Session.playerNetId = p.netid
                                    Session.playerUserId = tonumber(p.userid or p.userID or p.user_id or p.uid) or Session.playerUserId
                                    PullPlayer(p.netid)
                                    break
                                end
                            end
                        end
                        return false
                    end
                end
            end
            if cleanTxt:find("spun the wheel") and cleanTxt:find("%[FAKE%]") then
                if GetPlayerList then
                    for _, p in pairs(GetPlayerList()) do
                        if p and ContainsName(cleanTxt, p.name) then
                            if Config.Opt.banFake then BanPlayer(p.netid) else KickPlayer(p.netid) end
                            HostLogs.totalBugs = HostLogs.totalBugs + 1
                            AddHostLog("BUG", cleanText(p.name) .. " used a fake spin (" .. (Config.Opt.banFake and "banned" or "kicked") .. ")")
                            sendInstant(MsgT("fake"))
                            if Session.active and p.netid == Session.playerNetId then
                                FullReset()
                                sendInstant(MsgT("stopped"))
                            end
                            break
                        end
                    end
                end
                return false
            end
            if Config.Opt.ruleDropDuringSpin and Session.active and not Session.onHold and Session.playerName
                and not IsChatLine(cleanTxt)
                and ContainsName(cleanTxt, Session.playerName)
                and cleanTxt:lower():find("dropped", 1, true)
                and (cleanTxt:lower():find("lock", 1, true) or cleanTxt:lower():find("gem", 1, true))
                and (Session.lampsReady or Session.lamp1Live or Session.lamp2Live
                    or Session.step == "WAITING_PLAYER_SPIN" or Session.step == "WAITING_PLAYER_SPIN_2") then
                AddHostLog("LOSS", cleanText(Session.playerName) .. " dropped extra locks/gems after the lamps turned on")
                ForceLose("dropped extra bet while lamps were on", "lose", false, true)
                return false
            end
            if Session.active and not Session.onHold and IsCollectLine(cleanTxt) then
                local count, itemType = cleanTxt:match("Collected%s+(%d+)%s+(.+)%s*")
                if count and itemType then
                    local itemStr = cleanText(itemType):lower()
                    if itemStr:find("^creativeps") or itemStr:find("lock") or itemStr:find("gem") then
                        if Session.step == "WAITING_PLAYER_SPIN" or Session.step == "WAITING_PLAYER_SPIN_2" then
                            if Session.convertTime and (os.time() - Session.convertTime) <= 20 then
                                local worthEach = 1
                                if itemStr:find("blue gem") then worthEach = 10000
                                elseif itemStr:find("diamond lock") then worthEach = 100
                                elseif itemStr:find("black gem") then worthEach = 1000000 end
                                local extra = (tonumber(count) or 0) * worthEach
                                Session.betAmount = (Session.betAmount or 0) + extra
                                AddHostLog("BET", "`wExtra `6" .. extra .. " WL `wpicked up after converting")
                                return false
                            end
                            DoTimeout("dropped locks while spinning")
                            return false
                        end
                        local bet = tonumber(count) or 0
                        local id = 242
                        if itemStr:find("blue gem") then id = 7188
                        elseif itemStr:find("diamond lock") then id = 1796
                        elseif itemStr:find("black gem") then id = 11550 end
                        if Session.step == "COLLECTING" or Session.step == "WAITING_BET" then
                            QuickConvert()
                            return false
                        end
                        table.insert(Session.accumulatedBets, { id = id, amount = bet })
                        QuickConvert()
                        return false
                    end
                end
            end
            if Session.active and not Session.onHold and cleanTxt:lower():find("spun the wheel", 1, true) and not IsChatLine(cleanTxt) and not cleanTxt:find("%[FAKE") then
                local num = cleanTxt:match("and got (%d+)")
                local spinNetId = nil
                local spinWho = cleanTxt:match("^%s*(.-)%s+spun the wheel")
                if spinWho and GetPlayerList then
                    for _, p in pairs(GetPlayerList()) do
                        if p and SameName(p.name, spinWho) then
                            local uid = tonumber(p.userid or p.userID or p.user_id or p.uid)
                            if Session.playerUserId and uid then
                                if uid == tonumber(Session.playerUserId) then spinNetId = tonumber(p.netid) break end
                            elseif SameName(p.name, Session.playerName) then
                                spinNetId = tonumber(p.netid) break
                            end
                        end
                    end
                end
                if num then
                    local val = tonumber(num)
                    if IsPlayerSpin(cleanTxt, spinNetId) then
                        local st = Session.step
                        if (st == "WAITING_PLAYER_SPIN" or st == "WAITING_PLAYER_SPIN_2" or st == "WAITING_HOST_SPIN") and not Session.forced then
                            if CheckSpinRules() then return false end
                        end
                        AddHostLog("SPIN", cleanText(Session.playerName) .. " spun `6" .. val .. (Session.is2R and ((Session.step == "WAITING_PLAYER_SPIN") and " `7(room 1)" or " `7(room 2)") or ""))
                        if Session.step == "WAITING_PLAYER_SPIN" then
                            if Session.is2R then
                                Session.playerSpin1 = val
                                Session.step = "WAITING_PLAYER_SPIN_2"
                                Session.sessionToken = Session.sessionToken + 1
                                sendInstant(MsgT("spin2"))
                                StartTimer(Session.sessionToken, Config.Opt.spin2Time, function()
                                    DoTimeout()
                                end)
                                return false
                            else
                                Session.playerSpin1 = val
                                Session.step = "WAITING_HOST_SPIN"
                                Session.sessionToken = Session.sessionToken + 1
                                local hostSpinToken = Session.sessionToken
                                HostThread(function() HostWait(Config.Opt.dHostSpin); SpinHostWheelWithRetry(hostSpinToken) end)
                                return false
                            end
                        elseif Session.step == "WAITING_PLAYER_SPIN_2" then
                            Session.playerSpin2 = val
                            Session.step = "WAITING_HOST_SPIN"
                            Session.sessionToken = Session.sessionToken + 1
                            local hostSpinToken = Session.sessionToken
                            HostThread(function() HostWait(Config.Opt.dHostSpin); SpinHostWheelWithRetry(hostSpinToken) end)
                            return false
                        end
                    end
                    local localPlayer = GetLocal and GetLocal() or nil
                    local myName = localPlayer and cleanText(localPlayer.name):lower() or ""
                    if Session.step == "WAITING_HOST_SPIN" and myName ~= "" and ContainsName(cleanTxt, localPlayer.name) then
                        Session.hostSpin = val
                        HostThread(function() ReturnToStandSpot() end)
                        AddHostLog("SPIN", "Host spun `6" .. val)
                        Session.step = "EVALUATING"
                        Session.sessionToken = Session.sessionToken + 1
                        HostThread(function()
                            HostWait(Config.Opt.dResult)
                            if not Session.is2R then
                                OutcomeLamp1Only()
                                local hScore = GetScore(Session.mode, Session.hostSpin, false)
                                local pScore = GetScore(Session.mode, Session.playerSpin1, true)
                                if pScore == -1 then
                                    HostThread(function()
                                        if Sleep then Sleep(100) end
                                        sendInstant(Config.LoseMessage)
                                    end)
                                    HostLogs.totalGames = HostLogs.totalGames + 1
                                    HostLogs.totalLosses = HostLogs.totalLosses + 1
                                    HostLogs.totalProfitLoss = HostLogs.totalProfitLoss + Session.betAmount
                                    LogGame("LOSS", 0, "P " .. ScoreText(pScore) .. " vs H " .. ScoreText(hScore))
                                elseif pScore > hScore then
                                    local mult = RoomMult(Session.mode, pScore)
                                    local total = Session.betAmount * mult
                                    HostThread(function()
                                        if Sleep then Sleep(100) end
                                        sendInstant(FormatWinMessage(total))
                                    end)
                                    DropPayout(total)
                                    HostLogs.totalGames = HostLogs.totalGames + 1
                                    HostLogs.totalWins = HostLogs.totalWins + 1
                                    HostLogs.totalProfitLoss = HostLogs.totalProfitLoss - (total - Session.betAmount)
                                    LogGame("WIN", total, "P " .. ScoreText(pScore) .. " vs H " .. ScoreText(hScore))
                                else
                                    HostThread(function()
                                        if Sleep then Sleep(100) end
                                        sendInstant(Config.LoseMessage)
                                    end)
                                    HostLogs.totalGames = HostLogs.totalGames + 1
                                    HostLogs.totalLosses = HostLogs.totalLosses + 1
                                    HostLogs.totalProfitLoss = HostLogs.totalProfitLoss + Session.betAmount
                                    LogGame("LOSS", 0, "P " .. ScoreText(pScore) .. " vs H " .. ScoreText(hScore))
                                end
                            else
                                local hScore = GetScore(Session.mode, Session.hostSpin, false)
                                local p1Score = GetScore(Session.mode, Session.playerSpin1, true)
                                local p2Score = GetScore(Session.mode, Session.playerSpin2, true)
                                local r1Valid = (p1Score ~= -1)
                                local r2Valid = (p2Score ~= -1)
                                local r1Win = r1Valid and (p1Score > hScore)
                                local r2Win = r2Valid and (p2Score > hScore)
                                local r1Lose = (p1Score < hScore) or (p1Score == hScore) or (p1Score == -1)
                                local r2Lose = (p2Score < hScore) or (p2Score == hScore) or (p2Score == -1)
                                local m1 = RoomMult(Session.mode, p1Score)
                                local m2 = RoomMult(Session.mode, p2Score)
                                local p1IsX3 = m1 > 2
                                local p2IsX3 = m2 > 2
                                if r1Lose and r2Lose then
                                    OutcomeLamp1Only()
                                    HostThread(function()
                                        if Sleep then Sleep(100) end
                                        sendInstant(Config.LoseMessage)
                                    end)
                                    HostLogs.totalGames = HostLogs.totalGames + 1
                                    HostLogs.totalLosses = HostLogs.totalLosses + 1
                                    HostLogs.totalProfitLoss = HostLogs.totalProfitLoss + Session.betAmount
                                    LogGame("LOSS", 0, "both rooms lost")
                                elseif (r1Win and r2Lose) or (r1Lose and r2Win) then
                                    local winningSpinIsX3 = (r1Win and p1IsX3) or (r2Win and p2IsX3)
                                    if winningSpinIsX3 then
                                        local mult
                                        if r1Win then
                                            mult = m1
                                        else
                                            mult = m2
                                        end
                                        OutcomeLamp1Only()
                                        local total = math.floor((Session.betAmount * mult) / 2)
                                        HostThread(function()
                                            if Sleep then Sleep(100) end
                                            sendInstant(FormatWinMessage(total))
                                        end)
                                        DropPayout(total)
                                        HostLogs.totalGames = HostLogs.totalGames + 1
                                        HostLogs.totalWins = HostLogs.totalWins + 1
                                        HostLogs.totalProfitLoss = HostLogs.totalProfitLoss - (total - Session.betAmount)
                                        LogGame("WIN", total, "1 special room")
                                    else
                                        ReturnToStandSpot()
                                        ResetTieLamps()
                                        HostWait(Config.Opt.dLamp)
                                        EnsureLamps()
                                        OpenLamps()
                                        ResetRoundPreserveGame()
                                        Session.step = "WAITING_PLAYER_SPIN"
                                        AddHostLog("RESET", cleanText(Session.playerName or "?") .. " won only 1 room, spin again")
                                        sendInstant(MsgT("spin1"))
                                        StartTimer(Session.sessionToken, Config.Opt.respinTime, function()
                                            DoTimeout()
                                        end)
                                        return
                                    end
                                elseif r1Win and r2Win then
                                    OutcomeLamp1Only()
                                    local mult = (m1 + m2) / 2
                                    local total = math.floor(Session.betAmount * mult)
                                    HostThread(function()
                                        if Sleep then Sleep(100) end
                                        sendInstant(FormatWinMessage(total))
                                    end)
                                    DropPayout(total)
                                    HostLogs.totalGames = HostLogs.totalGames + 1
                                    HostLogs.totalWins = HostLogs.totalWins + 1
                                    HostLogs.totalProfitLoss = HostLogs.totalProfitLoss - (total - Session.betAmount)
                                    LogGame("WIN", total, "both rooms")
                                else
                                    OutcomeLamp1Only()
                                    HostThread(function()
                                        if Sleep then Sleep(100) end
                                        sendInstant(Config.LoseMessage)
                                    end)
                                    HostLogs.totalGames = HostLogs.totalGames + 1
                                    HostLogs.totalLosses = HostLogs.totalLosses + 1
                                    HostLogs.totalProfitLoss = HostLogs.totalProfitLoss + Session.betAmount
                                    LogGame("LOSS", 0, "2R")
                                end
                            end
                            local evalToken = Session.sessionToken
                            HostWait(Config.Opt.dNext)
                            if Session.active and not Session.onHold and Session.sessionToken == evalToken then
                                ResetRoundPreserveGame()
                                Session.step = "WAITING_BET"
                                HostThread(function()
                                    local resultToken = Session.sessionToken
                                    local modeTag = Session.mode:upper() .. " " .. (Session.is2R and "2R" or "1R")
                                    sendInstant(Config.DropBetMessage:format(modeTag), Config.Opt.dDrop)
                                    WaitPayout()
                                    if not Session.active or Session.sessionToken ~= resultToken then return end
                                    ReturnToStandSpot()
                                    if Sleep then Sleep(100) end
                                    StartTimer(Session.sessionToken, Config.Opt.betTime, function()
                                        DoTimeout()
                                    end)
                                end)
                            end
                        end)
                        return false
                    end
                end
            end
        end
    end
    return false
end)
AddHook("OnVariant", "SPIN_BUBBLE", function(var)
    if not Guard() then return false end
    if not var or var[0] ~= "OnTalkBubble" or not Config.Opt.bubble or not Session.active then return false end
    local text = tostring(var[2] or "")
    if not text:find("spun the wheel", 1, true) or text:find("`w[`9", 1, true) then return false end
    local nid = tonumber(var[1])
    local me = GetLocal and GetLocal() or nil
    local isHost = me and nid == me.netid
    local isPlayer = nid == Session.playerNetId
    if not isHost and not isPlayer then return false end
    local n = tonumber(cleanText(text):match("and got (%d+)"))
    if not n then return false end
    local shown
    if Session.mode == "leme" then
        shown = math.floor(n / 10) + (n % 10)
    else
        shown = GetScore(Session.mode, n, isPlayer and not isHost)
    end
    SendVariantList({ [0] = "OnTalkBubble", [1] = var[1], [2] = text .. " `w[`9" .. tostring(shown) .. "`w]", [3] = var[3] })
    return true
end)
local kicked = {}
HostEvery(2000, function()
        if Config.Opt.kickShadow and Session.active and Session.playerName and Session.playerNetId then
            local me = GetLocal and GetLocal() or nil
            for _, pl in pairs(GetPlayerList and GetPlayerList() or {}) do
                if pl and pl.netid and pl.netid ~= Session.playerNetId and not (me and pl.netid == me.netid)
                    and not kicked[pl.netid] and SameName(pl.name, Session.playerName) then
                    kicked[pl.netid] = true
                    KickPlayer(pl.netid)
                    AddHostLog("EXIT", "Kicked a shadow of " .. cleanText(Session.playerName))
                    logMsg("`4Kicked a shadow of `w" .. cleanText(Session.playerName))
                end
            end
        else
            kicked = {}
        end
end)
AddHook("OnVariant", "KICK_SHADOWS", function(var)
    if not Guard() then return false end
    if not var or var[0] ~= "OnSpawn" or not Config.Opt.kickShadow then return false end
    if not Session.active or not Session.playerName then return false end
    local info = tostring(var[1] or "")
    if info:find("type|local", 1, true) then return false end
    local nid = tonumber(info:match("netID|(%d+)"))
    local nm = info:match("name|([^\n]*)")
    if not nid or not nm or nid == Session.playerNetId then return false end
    if SameName(nm, Session.playerName) then
        local original = false
        for _, pl in pairs(GetPlayerList and GetPlayerList() or {}) do
            if pl and pl.netid == Session.playerNetId then original = true end
        end
        if original then
            KickPlayer(nid)
            AddHostLog("EXIT", "Kicked a shadow of " .. cleanText(Session.playerName))
        end
    end
    return false
end)
function WaitForLocalTile(tx, ty, timeoutMs)
    local elapsed = 0
    timeoutMs = timeoutMs or 4000
    while elapsed <= timeoutMs do
        local mx, my = GetMyPos()
        if mx == tx and my == ty then return true end
        if not Sleep then break end
        Sleep(200)
        elapsed = elapsed + 200
    end
    local mx, my = GetMyPos()
    return mx == tx and my == ty
end
function TeleportToPullSpot(pp)
    if not pp or not pp.x or not pp.y or (pp.x == 0 and pp.y == 0) then return false end
    local px, py = pp.x * 32, pp.y * 32
    local setter = (type(setPos) == "function" and setPos) or
                   (type(SetPos) == "function" and SetPos) or
                   (type(SetPosition) == "function" and SetPosition)
    if setter then
        local ok, result = pcall(setter, px, py)
        if ok and result ~= false and WaitForLocalTile(pp.x, pp.y, 600) then return true end
    end
    MoveTo(pp.x, pp.y)
    return WaitForLocalTile(pp.x, pp.y, 5000)
end
function PullPlayerAtSpot(netid)
    if not netid then return false end
    local pp = Positions.pullSpot
    if pp and pp.x ~= 0 and pp.y ~= 0 then
        local arrived = TeleportToPullSpot(pp)
        if not arrived then
            DevLog("pull spot not reached; pull skipped to avoid pulling from the wrong position")
            return false
        end
        if Sleep then Sleep(250) end
    end
    PullPlayer(netid)
    if Sleep then Sleep(650) end
    return true
end
AddHook("OnVariant", "PLAYER_RESPAWN_PULLBACK", function(var)
    if not Guard() then return false end
    if not var or var[0] ~= "OnSpawn" or not Session.active or not Session.playerName then return false end
    local info = tostring(var[1] or "")
    if info:find("type|local", 1, true) then return false end
    local nid = tonumber(info:match("netID|(%d+)"))
    local nm = info:match("name|([^\n]*)")
    local matches = (nid and Session.playerNetId and nid == tonumber(Session.playerNetId)) or (nm and PlayerMatchesSession({ netid = nid, name = nm }))
    if not matches then return false end
    local token = Session.sessionToken
    if (tonumber(Session.betAmount) or 0) > 0 and Session.step ~= "WAITING_BET" and Session.step ~= "IDLE" then
        HostThread(function()
            if Sleep then Sleep(3000) end
            if Session.active and Session.sessionToken == token and Session.playerNetId and (tonumber(Session.betAmount) or 0) > 0 then
                local ok = PullPlayerAtSpot(Session.playerNetId)
                if ok and Sleep then Sleep(1200) end
                if Session.active and Session.sessionToken == token then ReturnToStandSpot() end
            end
        end)
    else
        FullReset()
    end
    return false
end)
function AHCommand(type, packet)
    if not Guard() then return false end
          cleanPacket = packet:gsub("action|input\n|text|", "")
          msg = string.lower(cleanPacket)
    do
              cmd, num = cleanPacket:match("^/(%a+)%s+(%d+)%s*$")
        num = tonumber(num)
        if cmd and num and num > 0 then
            cmd = cmd:lower()
            if cmd == "dcw" then DropNeeds(SplitWL(num)) return true
            end
        end
        if cleanPacket:match("^/id%s*$") then
                  held = HeldItemId()
                  t1 = lampValid(Positions.lamp1) and TileFg(Positions.lamp1.x, Positions.lamp1.y) or nil
                  t2 = lampValid(Positions.lamp2) and TileFg(Positions.lamp2.x, Positions.lamp2.y) or nil
            logMsg("`wHolding: `6" .. tostring(held or "unknown") .. "   `wLamp 1: `6" .. tostring(t1 or "-") .. "   `wLamp 2: `6" .. tostring(t2 or "-"))
            return true
        end
    end
          tx, ty = GetMyPos()
    if packet:find("action|dialog_return") then
        if packet:find("buttonClicked|btn_close_panel") then return true end
              function has(name) return packet:find("dialog_name|" .. name, 1, true) ~= nil end
              function btn(name) return packet:find("buttonClicked|" .. name, 1, true) ~= nil end
              function chk(name) return packet:find(name .. "|1", 1, true) ~= nil end
              function val(key) return packet:match(key .. "|([^\n]+)") end
              function text(key) return packet:match(key .. "|([^\n]*)") end
              function clamp(v, lo, hi)
            v = math.floor(v)
            if v < lo then v = lo end
            if v > hi then v = hi end
            return v
        end
              function setNum(tbl, field, key, lo, hi)
            local v = tonumber(val(key))
            if v then tbl[field] = clamp(v, lo, hi) end
        end
        if not has("temp_set_menu") then ResetArm = nil end
        if not btn("btn_reset_sec") then SecArm = nil end
        if btn("btn_reset_sec") then
            for dname, info in pairs(SECRESET) do
                if has(dname) then
                    if SecArm == dname then
                        SecArm = nil
                        info.reset()
                        SaveConfigToFile()
                        logMsg("`4" .. info.name .. " reset")
                    else
                        SecArm = dname
                    end
                    M[info.show]()
                    return true
                end
            end
        end
        if btn("btn_back_main") then LastSec = nil M.main() return true end
        if btn("btn_back_sec") then if LastSec and M[LastSec] then M[LastSec]() else M.main() end return true end
        if btn("btn_back_set") then M.settings() return true end
        if btn("btn_back_logs") then M.logs() return true end
              pages = {
            btn_nav_gameset = M.modes, btn_nav_pos = M.spots, btn_nav_limits = M.bets, btn_nav_msgs = M.texts,
            btn_nav_timers = M.timers, btn_nav_rules = M.rules, btn_nav_conv = M.convert, btn_nav_bank = M.bank,
            btn_nav_drop = M.drop, btn_nav_spam = M.spam, btn_nav_sb = M.sb, btn_nav_lamp = M.lamp,
            btn_nav_champ = function() logMsg("`4Champagne is [SOON]") M.auto() end, btn_nav_calc = M.calc, btn_nav_lang = M.lang,
            btn_nav_prof = M.profiles, btn_nav_hostopts = M.hostopts,
            btn_nav_dev = function() if IsDev() then M.dev() end end
        }
        if has("temp_main_menu") then
                  secs = { btn_sec_setup = "setup", btn_sec_locks = "locks", btn_sec_auto = "auto", btn_sec_tools = "tools" }
            for id, name in pairs(secs) do
                if btn(id) then LastSec = name M[name]() return true end
            end
                  top = { btn_nav_cmd = M.commands, btn_nav_dev = M.dev, btn_nav_set = M.settings, btn_nav_help = M.help, btn_nav_logs = M.logs, btn_nav_ctrl = M.control }
            for id, fn in pairs(top) do
                if btn(id) then LastSec = nil fn() return true end
            end
        end
        if has("temp_sec_menu") or has("temp_set_menu") then
            for id, fn in pairs(pages) do
                if btn(id) then fn() return true end
            end
        end
        if has("temp_logs_menu") then
                  filters = {
                view_log_all = "ALL", view_log_bet = "BET", view_log_spin = "SPIN", view_log_win = "WIN",
                view_log_loss = "LOSS", view_log_timeout = "TIMEOUT", view_log_exit = "EXIT",
                view_log_bank = "BANK"
            }
            for id, f in pairs(filters) do
                if btn(id) then M.sublog(f) return true end
            end
            if btn("btn_clear_logs") then
                HostLogs.entries = {}
                HostLogs.totalProfitLoss = 0
                HostLogs.totalGames = 0
                HostLogs.totalWins = 0
                HostLogs.totalLosses = 0
                HostLogs.totalTimeouts = 0
                HostLogs.totalBugs = 0
                SaveConfigToFile()
                logMsg("`4Logs cleared")
                M.logs()
                return true
            end
        end
        if has("temp_gameset_menu") and btn("btn_save_gameset") then
            Config.EnableReme = chk("chk_reme")
            Config.EnableQeme = chk("chk_qeme")
            Config.EnableLeme = chk("chk_leme")
            Config.Enable1R = chk("chk_1r")
            Config.Enable2R = chk("chk_2r")
                  dd = val("drop_direction")
            if dd then dd = dd:lower(); if dd == "left" or dd == "right" then Config.DropDirection = dd end end
                  tR = val("trig_reme") if tR then Config.TriggerReme = tR end
                  tQ = val("trig_qeme") if tQ then Config.TriggerQeme = tQ end
                  tL = val("trig_leme") if tL then Config.TriggerLeme = tL end
                  t2 = val("trig_2r") if t2 then Config.Trigger2R = t2 end
                  t1 = val("trig_1r") if t1 then Config.Trigger1R = t1 end
            Config.Msg = Config.Msg or {}
                  exitCommand = text("mode_exit_cmd")
            if exitCommand ~= nil and exitCommand ~= "" then Config.TriggerExit = exitCommand end
            SaveConfigToFile()
            logMsg("`2Modes saved")
            M.modes()
            return true
        end
        if has("temp_limits_menu") and btn("btn_save_limits") then
                  mn = tonumber(val("input_min_bet")) if mn then Config.MinBet = math.floor(mn) end
                  mx = tonumber(val("input_max_bet")) if mx then Config.MaxBet = math.floor(mx) end
            SaveConfigToFile()
            logMsg("`2Bet limits saved")
            M.bets()
            return true
        end
        if has("temp_msgs_menu") and btn("btn_save_msgs") then
            Config.Opt.talk = chk("chk_talk")
                  wm = text("input_win_msg") if wm then Config.WinMessage = wm end
                  lm = text("input_lose_msg") if lm then Config.LoseMessage = lm end
                  dm = text("input_drop_msg") if dm then Config.DropBetMessage = dm end
            for _, it in ipairs(MSG_ORDER) do
                      v = text("m_" .. it[1])
                if v then Config.Msg[it[1]] = v end
            end
            SaveConfigToFile()
            logMsg("`2Messages saved")
            M.texts()
            return true
        end
        if has("temp_timers_menu") and (btn("btn_pre_fast") or btn("btn_pre_norm")) then
                  pick = btn("btn_pre_fast") and TIMER_PRESETS.fast or TIMER_PRESETS.normal
            for k, v in pairs(pick) do Config.Opt[k] = v end
            SaveConfigToFile()
            logMsg("`2Delays set")
            M.timers()
            return true
        end
        if has("temp_timers_menu") and btn("btn_save_timers") then
                  O = Config.Opt
            setNum(O, "betTime", "opt_bet", 10, 900)
            setNum(O, "spinTime", "opt_spin", 15, 900)
            setNum(O, "spin2Time", "opt_spin2", 15, 900)
            setNum(O, "respinTime", "opt_respin", 15, 900)
            setNum(O, "rejoin", "opt_rejoin", 10, 900)
            O.warn10 = chk("chk_opt_warn")
            setNum(O, "dCollect", "opt_dcollect", 0, 10000)
            setNum(O, "dExtraBet", "opt_dextrabet", 0, 15000)
            setNum(O, "dLamp", "opt_dlamp", 0, 10000)
            setNum(O, "dHostSpin", "opt_dhost", 0, 10000)
            setNum(O, "dResult", "opt_dresult", 0, 10000)
            setNum(O, "dReset", "opt_dreset", 0, 10000)
            setNum(O, "dNext", "opt_dnext", 0, 10000)
            setNum(O, "dDrop", "opt_ddrop", 0, 10000)
            setNum(O, "dMsg", "opt_dmsg", 0, 10000)
            setNum(O, "dLampPunch", "opt_dlpunch", 0, 5000)
            setNum(O, "dLampGap", "opt_dlgap", 0, 5000)
            SaveConfigToFile()
            logMsg("`2Timers saved")
            for k, m in pairs(TIMER_MINS) do
                if (tonumber(O[k]) or 0) < m then
                    logMsg("`4Warning: some delays are very low, this can cause bugs")
                    break
                end
            end
            M.timers()
            return true
        end
        if has("temp_rules_menu") and btn("btn_save_rules") then
                  O = Config.Opt
            O.ruleOutside = chk("chk_rule_out")
            O.ruleLemeOut = chk("chk_rule_leme")
            O.ruleLamp = chk("chk_rule_lamp")
            O.ruleMulti = chk("chk_rule_multi")
            O.ruleDropDuringSpin = chk("chk_rule_drop_spin")
            O.bubble = chk("chk_opt_bubble")
            O.fastWheel = chk("chk_opt_fast")
            O.banFake = chk("chk_opt_ban")
            setNum(O, "spinRange", "opt_range", 1, 30)
            SaveConfigToFile()
            logMsg("`2Game rules saved")
            M.rules()
            return true
        end
        if has("temp_conv_menu") then
                  C = Config.Conv
                  function num(key, cur, lo, hi)
                local v = tonumber(val(key))
                if not v then return cur end
                return clamp(v, lo, hi)
            end
            C.auto = chk("chk_c_auto")
            C.afterBet = chk("chk_c_bet")
            C.idle = chk("chk_c_idle")
            C.up1 = chk("chk_c_up1")
            C.up2 = chk("chk_c_up2")
            C.up3 = chk("chk_c_up3")
            C.n1 = num("in_n1", C.n1, 0, 50)
            C.n2 = num("in_n2", C.n2, 0, 50)
            C.n3 = num("in_n3", C.n3, 0, 50)
            C.keep1 = num("in_keep1", C.keep1, 0, 999999)
            C.keep2 = num("in_keep2", C.keep2, 0, 999999)
            C.keep3 = num("in_keep3", C.keep3, 0, 999999)
            C.delay = num("in_delay", C.delay, 100, 5000)
            C.shatter = chk("chk_c_sh")
            C.sh2 = chk("chk_c_sh2")
            C.sh3 = chk("chk_c_sh3")
            C.sh4 = chk("chk_c_sh4")
                  ph = val("in_phone")
            if ph and ph:match("^%d+$") then C.phone = ph end
            C.hidePhone = chk("chk_c_hide")
            SaveConfigToFile()
            if btn("btn_conv_now") then
                HostThread(function() ConvertRound() end)
                logMsg("`2Converting...")
            elseif btn("btn_up1") then ConvertNow(1)
            elseif btn("btn_up2") then ConvertNow(2)
            elseif btn("btn_up3") then ConvertNow(3)
            elseif btn("btn_sh2") then ShatterNow(2)
            elseif btn("btn_sh3") then ShatterNow(3)
            elseif btn("btn_sh4") then ShatterNow(4)
            elseif btn("btn_save_conv") then
                logMsg("`2Convert settings saved")
            end
            M.convert()
            return true
        end
        if has("temp_bank_menu") then
                  B = Config.Bank
            B.on = chk("chk_bank_on")
            setNum(B, "trigger", "bank_trigger", 1, 999999)
            setNum(B, "amount", "bank_amount", 1, 999999)
            B.wdOn = chk("chk_bank_wd")
            setNum(B, "wdBelow", "bank_wdbelow", 0, 999999)
            setNum(B, "wdAmount", "bank_wdamount", 1, 999999)
            setNum(B, "manual", "bank_manual", 1, 999999)
            SaveConfigToFile()
            if btn("btn_bank_dep") then
                if BankDeposit(B.manual) then
                    logMsg("`2Deposit `e" .. B.manual .. " BGL")
                    AddHostLog("BANK", "Deposited `e" .. B.manual .. " BGL `7(manual)")
                end
            elseif btn("btn_bank_wd") then
                if BankWithdraw(B.manual) then
                    logMsg("`4Withdraw `e" .. B.manual .. " BGL")
                    AddHostLog("BANK", "Withdrew `e" .. B.manual .. " BGL `7(manual)")
                end
            elseif btn("btn_bank_save") then
                logMsg("`2Bank saved")
            end
            M.bank()
            return true
        end
        if has("temp_drop_menu") then
                  amt = tonumber(val("drop_amt"))
            CalcState.drop = amt and tostring(math.floor(amt)) or CalcState.drop
            if amt and amt >= 1 then
                amt = math.floor(amt)
                if btn("btn_drop_w") then DropNeeds({ amt, 0, 0, 0 })
                elseif btn("btn_drop_d") then DropNeeds({ 0, amt, 0, 0 })
                elseif btn("btn_drop_b") then DropNeeds({ 0, 0, amt, 0 })
                elseif btn("btn_drop_bl") then DropNeeds({ 0, 0, 0, amt })
                elseif btn("btn_drop_c") then DropNeeds(SplitWL(amt)) end
            end
            M.drop()
            return true
        end
        if has("temp_spam_menu") then
                  sm = text("input_spam_msg") if sm then Config.SpamMessage = sm end
                  sd = tonumber(val("input_spam_delay")) if sd then Config.SpamDelay = clamp(sd, 1, 3600) end
            Config.SpamRainbow = chk("chk_rainbow")
            Config.SpamRandomColor = chk("chk_random")
            Config.SpamIdleOnly = chk("chk_idle_only")
            if btn("btn_toggle_spam") then
                Config.AutoSpam = not Config.AutoSpam
                logMsg(Config.AutoSpam and "`2Spam started" or "`4Spam stopped")
            elseif btn("btn_save_spam") then
                logMsg("`2Spam saved")
            end
            SaveConfigToFile()
            M.spam()
            return true
        end
        if has("temp_sb_menu") then
                  C = Config.SB
                  t = text("sb_text") if t then C.text = t end
            setNum(C, "total", "sb_total", 1, 9999)
            setNum(C, "delay", "sb_delay", 5, 3600)
            C.idleOnly = chk("chk_sb_idle")
            if btn("btn_sb_toggle") then
                if C.on then
                    C.on = false
                    logMsg("`4SB stopped")
                elseif C.text == "" then
                    logMsg("`4Type an SB message first")
                else
                    C.on = true
                    SBRun.count = 0
                    logMsg("`2SB started")
                end
            elseif btn("btn_sb_save") then
                logMsg("`2SB saved")
            end
            SaveConfigToFile()
            M.sb()
            return true
        end
        if has("temp_lamp_menu") then
                  L = Config.Lamp
            L.auto = chk("chk_lamp_auto")
            setNum(L, "id", "lamp_id", 0, 99999)
            SaveConfigToFile()
            if btn("btn_lamp_place") then
                HostThread(function()
                    ReturnToStandSpot()
                    local keep = Session.is2R
                    Session.is2R = true
                    EnsureLamps()
                    Session.is2R = keep
                end)
            elseif btn("btn_lamp_read") then
                      t1 = lampValid(Positions.lamp1) and TileFg(Positions.lamp1.x, Positions.lamp1.y) or nil
                      t2 = lampValid(Positions.lamp2) and TileFg(Positions.lamp2.x, Positions.lamp2.y) or nil
                logMsg("`wHolding: `6" .. tostring(HeldItemId() or "unknown") .. "   `wLamp 1: `6" .. tostring(t1 or "-") .. "   `wLamp 2: `6" .. tostring(t2 or "-"))
            elseif btn("btn_lamp_save") then
                logMsg("`2Lamp saved")
            end
            M.lamp()
            return true
        end
        if has("temp_champ_menu") then
                  C = Config.Champ
            C.on = chk("chk_champ_on")
            setNum(C, "minBGL", "champ_min", 1, 99999)
            setNum(C, "cost", "champ_cost", 1, 9999)
            setNum(C, "id", "champ_id", 1, 999999)
                  cb = val("champ_btn") if cb then C.button = cb end
            SaveConfigToFile()
            if btn("btn_champ_test") then
                BuyAndUseChampagne()
            elseif btn("btn_champ_save") then
                logMsg("`2Champagne saved")
            end
            M.champ()
            return true
        end
        if has("temp_calc_menu") then
            CalcState.expr = text("calc_expr") or ""
            CalcState.err, CalcState.result = nil, nil
            if btn("btn_calc_go") then
                if CalcState.expr ~= "" then
                          r, e = CalcEval(CalcState.expr)
                    CalcState.result, CalcState.err = r, e
                end
            end
            M.calc()
            return true
        end
        if has("temp_ctrl_menu") then
            if btn("btn_hold_game") then
                if Session.active and not Session.onHold then Session.onHold = true Session.heldStep = Session.step logMsg("`1Game paused") else logMsg("`4No active game") end
            elseif btn("btn_continue_game") then
                if Session.active and Session.onHold then Session.onHold = false Session.step = Session.heldStep logMsg("`3Game resumed") else logMsg("`4No paused game") end
            elseif btn("btn_stop_game") then
                StopGame()
                logMsg("`4Game stopped")
            end
            M.control()
            return true
        end
        if has("temp_lang_menu") then
            for _, lg in ipairs(LANG_LIST) do
                if btn("btn_lang_" .. lg[1]) then
                    Config.Opt.lang = lg[1]
                    if chk("chk_lang_msgs") then ApplyLangMessages(lg[1]) end
                    SaveConfigToFile()
                    logMsg("`2Language: " .. lg[2])
                end
            end
            M.lang()
            return true
        end
        if has("temp_backup_menu") then
            if btn("btn_import") then
                      ok, res = ImportCode(text("backup_paste"))
                logMsg(ok and ("`2Imported " .. tostring(res) .. " settings") or ("`4Import failed: " .. tostring(res)))
            end
            M.backup()
            return true
        end
        if btn("btn_back_dev") then if IsDev() then M.dev() end return true end
        if has("temp_dev_menu") or has("temp_devbugs_menu") then
            if not IsDev() then return true end
                  O = Config.Opt
            if has("temp_devbugs_menu") then
                if btn("btn_clear_bugs") then
                          keep = {}
                    for _, e in ipairs(HostLogs.entries) do if e.type ~= "BUG" then keep[#keep + 1] = e end end
                    HostLogs.entries = keep
                    HostLogs.totalBugs = 0
                    SaveConfigToFile()
                end
                M.devbugs()
                return true
            end
            O.debug = chk("chk_dev_debug")
            setNum(O, "spinRange", "dev_range", 1, 30)
            if btn("btn_dev_bugs") then M.devbugs() return true end
            if btn("btn_dev_dump") then
                      st = Session
                logMsg("`3[dev] `wstep " .. tostring(st.step) .. " mode " .. tostring(st.mode) .. (st.is2R and " 2R" or " 1R") .. " spins " .. tostring(st.spinCount))
                logMsg("`3[dev] `wlamps " .. tostring(st.lamp1On) .. "/" .. tostring(st.lamp2On) .. " live " .. tostring(st.lamp1Live) .. "/" .. tostring(st.lamp2Live) .. " gate " .. tostring(st.gateOpen) .. " ready " .. tostring(st.lampsReady))
                logMsg("`3[dev] `wplayer " .. cleanText(st.playerName or "-") .. " net " .. tostring(st.playerNetId) .. " bet " .. tostring(st.betAmount) .. " forced " .. tostring(st.forced))
            elseif btn("btn_dev_lampon") then HostThread(function() SetLamps(true, true) end)
            elseif btn("btn_dev_lampoff") then HostThread(CloseLamps)
            elseif btn("btn_dev_gate") then HostThread(ForceGate)
            elseif btn("btn_dev_stop") then if Session.active then FullReset() end
            end
            SaveConfigToFile()
            M.dev()
            return true
        end
        if has("temp_prof_menu") then
            for i = 1, 3 do
                      nm = text("prof_name" .. i)
                if nm then
                    nm = nm:gsub("[|\r\n]", " "):sub(1, 16)
                    if nm ~= "" then Config.Prof[i].name = nm end
                end
            end
            for i = 1, 3 do
                if btn("btn_prof_load" .. i) then
                          ok, err = ProfileLoad(i)
                    logMsg(ok and ("`2Loaded preset `w" .. Config.Prof[i].name) or ("`4Could not load: " .. tostring(err)))
                elseif btn("btn_prof_save" .. i) then
                    ProfileSave(i)
                    logMsg("`2Saved your settings in preset `w" .. Config.Prof[i].name)
                end
            end
            SaveConfigToFile()
            M.profiles()
            return true
        end
        if has("temp_hostopts_menu") then
                  O = Config.Opt
            O.kickShadow = chk("chk_ho_shadow")
            O.modfly = chk("chk_ho_modfly")
            if not O.modfly and ChangeValue then pcall(ChangeValue, "[C] Modfly", false) end
            ApplyModfly()
            SaveConfigToFile()
            if btn("btn_save_hostopts") then logMsg("`2Host options saved") end
            M.hostopts()
            return true
        end
        if has("temp_set_menu") then
                  O = Config.Opt
                  tg = text("opt_tag")
            if tg and tg ~= "" then O.tag = tg end
            setNum(O, "autosave", "opt_auto", 0, 3600)
            if btn("btn_save_all") then
                ResetArm = nil
                if SaveConfigToFile() then logMsg("`2Saved") end
            elseif btn("btn_nav_backup") then
                M.backup()
                return true
            elseif btn("btn_reload") then
                ResetArm = nil
                      ok, err = ReloadConfig()
                logMsg(ok and "`2Reloaded from file" or ("`4Reload failed: " .. tostring(err)))
            elseif btn("btn_reset_set") then
                if ResetArm == "set" then
                    ResetArm = nil
                    ResetConfig(false)
                    logMsg("`4Settings reset (spots and logs kept)")
                else
                    ResetArm = "set"
                end
            elseif btn("btn_reset_all") then
                if ResetArm == "all" then
                    ResetArm = nil
                    ResetConfig(true)
                    logMsg("`4Everything reset")
                else
                    ResetArm = "all"
                end
            else
                ResetArm = nil
                SaveConfigToFile()
            end
            M.settings()
            return true
        end
    end
    if msg:find("^/pwheel1%f[%A]") then
        Positions.playerWheel1 = { x = tx, y = ty }
        SaveConfigToFile()
        logMsg("`3Player wheel 1 set!")
        return false
    elseif msg:find("^/pwheel2%f[%A]") then
        Positions.playerWheel2 = { x = tx, y = ty }
        SaveConfigToFile()
        logMsg("`3Player wheel 2 set!")
        return false
    elseif msg:find("^/dev%f[%A]") and IsDev() then
        M.dev()
        return true
    elseif msg:find("^/wheel1%f[%A]") then
        Positions.hostWheel1 = { x = tx, y = ty }
        SaveConfigToFile()
        logMsg("`3Host Wheel 1 set!")
        return false
    elseif msg:find("^/wheel[345]%f[%A]") then
        local n = msg:match("^/wheel(%d)")
        Positions["hostWheel" .. n] = { x = tx, y = ty }
        SaveConfigToFile()
        logMsg("`3Host Wheel " .. n .. " set!")
        return false
    elseif msg:find("^/wheel2%f[%A]") then
        Positions.hostWheel2 = { x = tx, y = ty }
        SaveConfigToFile()
        logMsg("`3Host Wheel 2 set!")
        return false
    elseif msg:find("^/displaybox2%f[%A]") then
        Positions.displayBox2 = { x = tx, y = ty }
        SaveConfigToFile()
        logMsg("`3Display Box 2 set!")
        return false
    elseif msg:find("^/displaybox%f[%A]") then
        Positions.displayBox = { x = tx, y = ty }
        SaveConfigToFile()
        logMsg("`3Display Box set!")
        return false
    elseif msg:find("^/standspot%f[%A]") then
        Positions.standSpot = { x = tx, y = ty }
        SaveConfigToFile()
        logMsg("`3Stand Spot set!")
        ReturnToStandSpot()
        return false
    elseif msg:find("^/pullspot%f[%A]") then
        Positions.pullSpot = { x = tx, y = ty }
        SaveConfigToFile()
        logMsg("`3Pull Spot set!")
        return false
    elseif msg:find("^/dropspot%f[%A]") then
        Positions.dropSpot = { x = tx, y = ty }
        SaveConfigToFile()
        logMsg("`3Drop Spot set!")
        return false
    elseif msg:find("^/lamp1%f[%A]") then
        Positions.lamp1 = { x = tx, y = ty }
        SaveConfigToFile()
        logMsg("`3Lamp 1 set!")
        return false
    elseif msg:find("^/lamp2%f[%A]") then
        Positions.lamp2 = { x = tx, y = ty }
        SaveConfigToFile()
        logMsg("`3Lamp 2 set!")
        return false
    elseif msg:find("^/gate%f[%A]") then
        if lampValid(Positions.doorGate) then
            HostThread(function()
                ForceGate()
                logMsg(Session.gateOpen and "`2Gate: open" or "`4Gate: closed")
            end)
        else
            logMsg("`4Set the gate first with /dgate")
        end
        return true
    elseif msg:find("^/dgate%f[%A]") then
        Positions.doorGate = { x = tx, y = ty }
        SaveConfigToFile()
        logMsg("`3Dragon Gate set!")
        return false
    elseif msg:find("^/hold%f[%A]") then
        if Session.active and not Session.onHold then
            Session.onHold = true
            Session.heldStep = Session.step
            logMsg("`1Game paused. Use `0/continue`1 to resume.")
        else
            logMsg("`4No active session to hold.")
        end
        return true
    elseif msg:find("^/continue%f[%A]") then
        if Session.active and Session.onHold then
            Session.onHold = false
            Session.step = Session.heldStep
                  O = Config.Opt
                  resumeDur = ({ WAITING_BET = O.betTime, WAITING_PLAYER_SPIN = O.spinTime, WAITING_PLAYER_SPIN_2 = O.spin2Time })[Session.step]
            if resumeDur then
                StartTimer(Session.sessionToken, tonumber(resumeDur) or 30, function() DoTimeout() end)
            end
            logMsg("`3Game resumed.")
        else
            logMsg("`4No paused session to continue.")
        end
        return true
    elseif msg:find("^/ahmenu%f[%A]") then
        ShowMainTempMenu()
        return true
    elseif msg:find("^/commands%f[%A]") then
        ShowCommandsHelpMenu()
        return true
    elseif msg:find("^/stop%f[%A]") then
        StopGame()
        logMsg("`4Game stopped.")
        return true
    elseif msg == "/ahdb" then
        Config.Bank = Config.Bank or {}
              enable = not (Config.Bank.on or Config.Bank.wdOn)
        Config.Bank.on = enable
        Config.Bank.wdOn = enable
        SaveConfigToFile()
        logMsg(enable and "`2Auto bank deposits and withdrawals enabled." or "`4Auto bank deposits and withdrawals disabled.")
        return true
    elseif msg:match("^/wd%s+%d+$") then
              amount = tonumber(cleanPacket:match("^/wd%s+(%d+)$"))
        if amount and amount > 0 then
                  before = lockCount(3)
                  ok = BankWithdraw(amount)
            if ok and waitCount(3, before, true) then
                logMsg("`2Withdrew `w" .. amount .. " BGL")
                AddHostLog("BANK", "Withdrew `e" .. amount .. " BGL `7(manual command)")
            else
                logMsg(ok and "`4Bank withdrawal not confirmed; check bank balance and dialog." or "`4Invalid withdrawal amount.")
            end
        else
            logMsg("`4Usage: /wd <BGL amount>")
        end
        return true
    elseif msg:match("^/exitmsg") then
              t = cleanPacket:match("^/exitmsg%s?(.*)$") or ""
        Config.Msg = Config.Msg or {}
        Config.Msg.exitok = t
        SaveConfigToFile()
        logMsg(t == "" and "`2Exit message cleared." or "`2Exit message updated.")
        return true
    elseif msg:find("^/min ") then
              val = tonumber(cleanPacket:match("/min%s+(%d+)"))
        if val then
            Config.MinBet = val
            SaveConfigToFile()
            logMsg("`2Minimum bet set to: `w" .. val .. " WL")
        end
        return true
    elseif msg:find("^/max ") then
              val = tonumber(cleanPacket:match("/max%s+(%d+)"))
        if val then
            Config.MaxBet = val
            SaveConfigToFile()
            logMsg("`2Maximum bet set to: `w" .. (val == 0 and "No Max" or val .. " WL"))
        end
        return true
    elseif msg:find("^/enablespam%f[%A]") then
        Config.AutoSpam = true
        SaveConfigToFile()
        logMsg("`cAuto spam enabled!")
        return true
    elseif msg:find("^/disablespam%f[%A]") then
        Config.AutoSpam = false
        SaveConfigToFile()
        logMsg("`cAuto spam disabled!")
        return true
    elseif msg:find("^/enablereme%f[%A]") then
        Config.EnableReme = true
        SaveConfigToFile()
        logMsg("`cReme mode enabled!")
        return true
    elseif msg:find("^/disablereme%f[%A]") then
        Config.EnableReme = false
        SaveConfigToFile()
        logMsg("`cReme mode disabled!")
        return true
    elseif msg:find("^/enableqeme%f[%A]") then
        Config.EnableQeme = true
        SaveConfigToFile()
        logMsg("`cQeme mode enabled!")
        return true
    elseif msg:find("^/disableqeme%f[%A]") then
        Config.EnableQeme = false
        SaveConfigToFile()
        logMsg("`cQeme mode disabled!")
        return true
    elseif msg:find("^/enableleme%f[%A]") then
        Config.EnableLeme = true
        SaveConfigToFile()
        logMsg("`cLeme mode enabled!")
        return true
    elseif msg:find("^/disableleme%f[%A]") then
        Config.EnableLeme = false
        SaveConfigToFile()
        logMsg("`cLeme mode disabled!")
        return true
    elseif msg:find("^/enable2r%f[%A]") then
        Config.Enable2R = true
        SaveConfigToFile()
        logMsg("`c2R mode enabled!")
        return true
    elseif msg:find("^/disable2r%f[%A]") then
        Config.Enable2R = false
        SaveConfigToFile()
        logMsg("`c2R mode disabled!")
        return true
    elseif msg:find("^/reme ") then
              t = cleanPacket:match("/reme%s+(.+)")
        if t then Config.TriggerReme = t SaveConfigToFile() logMsg("`2Reme trigger updated to: `w" .. t) end
        return true
    elseif msg:find("^/qeme ") then
              t = cleanPacket:match("/qeme%s+(.+)")
        if t then Config.TriggerQeme = t SaveConfigToFile() logMsg("`2Qeme trigger updated to: `w" .. t) end
        return true
    elseif msg:find("^/leme ") then
              t = cleanPacket:match("/leme%s+(.+)")
        if t then Config.TriggerLeme = t SaveConfigToFile() logMsg("`2Leme trigger updated to: `w" .. t) end
        return true
    elseif msg:find("^/2r ") then
              t = cleanPacket:match("/2r%s+(.+)")
        if t then Config.Trigger2R = t SaveConfigToFile() logMsg("`22R trigger updated to: `w" .. t) end
        return true
    elseif msg:find("^/1r ") then
              t = cleanPacket:match("/1r%s+(.+)")
        if t then Config.Trigger1R = t SaveConfigToFile() logMsg("`21R switch trigger updated to: `w" .. t) end
        return true
    elseif msg:find("^/winmsg ") then
              t = cleanPacket:match("/winmsg%s+(.+)")
        if t then Config.WinMessage = t SaveConfigToFile() logMsg("`2Win message updated!") end
        return true
    elseif msg:find("^/losemsg ") then
              t = cleanPacket:match("/losemsg%s+(.+)")
        if t then Config.LoseMessage = t SaveConfigToFile() logMsg("`2Lose message updated!") end
        return true
    elseif msg:find("^/dropbetmsg ") then
              t = cleanPacket:match("/dropbetmsg%s+(.+)")
        if t then Config.DropBetMessage = t SaveConfigToFile() logMsg("`2Drop bet message updated!") end
        return true
    elseif msg:find("^/spammsg ") then
              t = cleanPacket:match("/spammsg%s+(.+)")
        if t then Config.SpamMessage = t SaveConfigToFile() logMsg("`2Spam message updated!") end
        return true
    elseif msg:find("^/spamtimer ") then
              secs = tonumber(cleanPacket:match("/spamtimer%s+(%d+)"))
        if secs then Config.SpamDelay = secs SaveConfigToFile() logMsg("`2Spam timer set!") end
        return true
    elseif msg:find("^/resetconfig%f[%A]") then
        ResetConfig(false)
        for k in pairs(Positions) do Positions[k] = { x = 0, y = 0 } end
        SaveConfigToFile()
        logMsg("`4Config reset to default!")
        return true
    end
    return false
end
AddHook("OnSendPacket", "REME_COMMAND_HOOK", AHCommand)
HostEvery(5000, function()
        pcall(ApplyModfly)
end)
ApplyModfly()
logMsg("`2Host ready. `wType /ahmenu to open the panel, /commands for the command list.")
end
local function tickAutoHost(now)
    for i = #hostTimers, 1, -1 do if hostTimers[i].done then table.remove(hostTimers, i) end end
    for _, t in ipairs(hostTimers) do
        if now >= t.at then
            t.at = now + t.ms
            local ok, e = pcall(t.f)
            if not ok then LogToConsole("`4Auto host: " .. tostring(e)) end
        end
    end
    local job = table.remove(hostJobs, 1)
    if job then
        local ok, e = pcall(job)
        if not ok then LogToConsole("`4Auto host: " .. tostring(e)) end
    end
end
do
    local ok, e = pcall(runAutoHost)
    if not ok then LogToConsole("`4Auto host failed to load: " .. tostring(e)) end
end
while not App.state.unloaded do
    Sleep(25)
    local now = Script.GetTime()
    if now >= (App.state.tileAt or 0) then App.state.tileAt = now + 100; pcall(World.tilePos) end
    do
        local due, kept, n = {}, 0, #App.pending
        for i = 1, n do
            local j = App.pending[i]
            if now >= j.at then due[#due + 1] = j else kept = kept + 1; App.pending[kept] = j end
        end
        for i = kept + 1, n do App.pending[i] = nil end
        for _, job in ipairs(due) do
            local ok, err = pcall(job.fn)
            if not ok then Tracker.write("Errors", "Queued action failed: " .. tostring(err)) end
        end
    end
    local okB, errB = pcall(function() Social.spamTick(now); Social.broadcastTick(now) end)
    if not okB then Tracker.write("Errors", "Spam/Broadcast: " .. tostring(errB)); App.prefs.SpamEnabled = false; App.state.sb.running = false; App.state.sdb.running = false end
    local okS, errS = pcall(Megaphone.loop)
    if not okS then Tracker.write("Errors", "Auto SB: " .. tostring(errS)); Megaphone.stop() end
    local okF, errF = pcall(World.fishTick, now)
    if not okF then Tracker.write("Errors", "Auto Fish: " .. tostring(errF)); App.state.fish.enabled = false end
    pcall(World.antiDcTick, now)
    pcall(Ui.chat.pump)
    pcall(Tracker.collect.pump)
    pcall(World.motion.tick)
    pcall(Arena.host.autoTick, now)
    pcall(Arena.host.bj21Tick, now)
    if now >= (Ui.box.at or 0) then Ui.box.at = now + 3000; pcall(Ui.box.apply) end
    pcall(Walker.tick, now)
    pcall(Gems.tick, now)
    pcall(World.extra.tick, now)
    pcall(World.more.tick, now)
    pcall(World.autos.tick, now)
    pcall(World.farm.tick, now)
    tickAutoHost(now)
    local okP, errP = pcall(World.ptht.tick, now)
    if not okP then Tracker.write("Errors", "PTHT: " .. tostring(errP)); World.ptht.job = nil end
    pcall(App.cloud.tick, now)
    pcall(World.showXYTick)
    local okM, errM = pcall(World.magTick, now)
    if not okM then Tracker.write("Errors", "Magplant: " .. tostring(errM)); App.state.mag.running = false end
    if now - App.state.lastRefresh > 500 then
        App.state.lastRefresh = now
        Panel.updateLiveText()
        App.state.logDirty = false
    end
    if now - App.state.lastRender > 120 then
        App.state.lastRender = now
        Panel.drawOverlay()
    end
end
Util.shutdown()
KillMe()
