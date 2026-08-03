<?php

require "db.php";  // Bu satır db.php dosyasını buraya dahil eder. 

  header("Content-Type: application/json; charset=utf-8"); //Sunucuya,sana gönderdiğim verinin türünün JSON olduğunu bildiriyorum,der.



$ilce= $_GET["ilce"] ?? null;  //URL'de ilce varsa alır,yoksa $ilce değişkenine null verir.
if($ilce) {
    $sql = "SELECT * FROM NobetciEczaneler WHERE District = :ilce"; //:ilce bir placeholderdır.
    $stmt = $conn->prepare($sql); 
  /* prepare() sql sorgusunu çalıştırılmaya hazırlar
   sorgu execute() çağrılana kadar çalışmaz
   :ilce gibi yer tutucuların değerleri henüz belli değildir */


    $stmt -> execute([     //execute(), :ilce yer tutucusuna gerçek değeri verir ve sorguyu veritabanında çalıştırır.
        "ilce"=> $ilce
    ]);
} else { 

$sql = "SELECT *FROM NobetciEczaneler";
    $stmt = $conn->query($sql); // $conn bağlantısını kullanarak $sql sorgusunu çalıştır ve sonucu $stmt değişkenine koy.
    /* $conn: db.php'den gelen PDO bağlantısı
       query(...) : Bu sql sorgusunu veritabanında çalıştır
       $sql:.Bir önceki satırda hazırladığımız sorgu
       $stmt:Sorgunun sonucunu tutan değişken  */
}     
 /*$row = $stmt -> fetch();
 $stmt=SQLdeki kayıtların tamamını temsil ediyor.
    fetch() ->Sıradaki satırı bana ver
    $row=Alınan tek satırdır.Her zaman tek bir kaydı temsil eder.

    */
 // var_dump($row); // $row değişkeninin içinde tam olarak ne olduğunu göstermektir.Sadece değeri değil,türünü ve detaylarını da gösterir.

 $rows = $stmt->fetchAll(PDO::FETCH_ASSOC); // pdo::fetch_assoc  = Sadece sütun isimleriyle dizi döndürür.


echo json_encode($rows,JSON_PRETTY_PRINT); //$rows'u JSON formatına çevir.

// json_pretty_print = Json'u insanlar rahat okuyabilsin diye güzel biçimlendir

