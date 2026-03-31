SELECT Uczestnik.PESEL ,Uczestnik.AdresEmail,Uczestnik.NumerTelefonu   FROM Uczestnik
INNER JOIN Osoba ON Uczestnik.PESEL = Osoba.PESEL

ORDER BY Uczestnik.PESEL

DELETE FROM Uczestnik
	WHERE Uczestnik.PESEL = '04261114478'
GO 

SELECT * FROM Osoba 
ORDER BY Osoba.PESEL