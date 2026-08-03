<?php

$serverName = "SUNUCU_ADRESINIZ";
$database = "VERITABANI_ADINIZ";
$username = "KULLANICI_ADINIZ";
$password = "SIFRENIZ";

try {               // Bu kodu çalıştırmayı dene
 
$conn = new PDO(      // new: Yeni bir nesne oluştur  PDO: PHPnin veritabanı bağlantı sınıfı  $conn:Oluşturulan bağlantıyı saklayacağımız değişken

"sqlsrv:Server=$serverName;Database=$database;TrustServerCertificate=true",
$username,
$password );
 
$conn->setAttribute(PDO::ATTR_ERRMODE,PDO::ERRMODE_EXCEPTION);
/* $conn: oluşturulan PDO bağlantısı
 setAttribute(): Bağlantının bir ayarını değiştirir
 PDO::ATTR_ERRMODE : Hata davranışı ayarı
 PDO::ERRMODE_EXCEPTION : Hata olursa exception oluştur
 */




} catch(PDOException $e) {  //catch:Eğer try içinde hata olursa buraya gel. PDOException:PDOnun oluşturduğu hata türü. $e:Oluşan hatayı tutan değişken

echo "Bağlantı başarısız.<br>";
echo $e->getMessage(); // Hatanın PDO tarafından üretilen gerçek,teknik açıklamasını döndürür.w
}
