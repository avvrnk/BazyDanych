SELECT Uczestnik.PESEL ,Uczestnik.AdresEmail,Uczestnik.NumerTelefonu   FROM Uczestnik
INNER JOIN Osoba ON Uczestnik.PESEL = Osoba.PESEL

ORDER BY Uczestnik.PESEL

UPDATE Uczestnik
	SET AdresEmail = 'adres@gmail.com'
	WHERE PESEL = '25041388375'
GO 

SELECT * FROM Uczestnik 
ORDER BY Uczestnik.PESEL