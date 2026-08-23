{- question 1 -}

unitPrice :: Int -> Int
unitPrice q
  | q <= 0    = 0
  | q >= 500  = 7
  | q >= 100  = 8
  | q >= 50   = 9
  | otherwise = 10

orderCost :: Int -> Int
orderCost qty
  | qty <= 0  = 0
  | qty < 20  = base + 25
  | otherwise = base
  where
    base = qty * unitPrice qty

orderCosts :: [Int] -> [Int]
orderCosts quantities = [ orderCost q | q <- quantities ]

totalRevenue :: [Int] -> Int
totalRevenue quantities = sum [ orderCost q | q <- quantities, q > 0 ]

bulkOrders :: [Int] -> [Int]
bulkOrders quantities = [ q | q <- quantities, q >= 100 ]

validCount :: [Int] -> Int
validCount quantities = length [ q | q <- quantities, q > 0 ]

totalRevenueRec :: [Int] -> Int
totalRevenueRec []     = 0
totalRevenueRec (x:xs) = orderCost x + totalRevenueRec xs


main :: IO ()
main = do
    print $ unitPrice 600
    print $ orderCost 15
    print $ orderCosts [600, 120, 15, 0, -3]
    print $ totalRevenue [600, 120, 15, 0, -3]
    print $ bulkOrders [600, 120, 15, 0, -3]
    print $ validCount [600, 120, 15, 0, -3]
    print $ totalRevenueRec [600, 120, 15, 0, -3]

{- question 2 -}
statusMessage :: Int -> String
statusMessage 200 = "OK"
statusMessage 201 = "Created"
statusMessage 400 = "Bad Request"
statusMessage 403 = "Forbidden"
statusMessage 404 = "Not Found"
statusMessage 500 = "Internal Server Error"
statusMessage _   = "Unknown"

category :: Int -> String
category c
  | c >= 200 && c < 300 = "Success"
  | c >= 400 && c < 500 = "Client Error"
  | c >= 500 && c < 600 = "Server Error"
  | otherwise           = "Other"

messagesFor :: [Int] -> [String]
messagesFor codes = [ statusMessage c | c <- codes ]

knownOnly :: [Int] -> [String]
knownOnly codes = [ statusMessage c | c <- codes, statusMessage c /= "Unknown" ]

errorCodes :: [Int] -> [Int]
errorCodes codes =
  [ c | c <- codes, category c == "Client Error" || category c == "Server Error" ]

errorReport :: [Int] -> [String]
errorReport codes =
  [ show c ++ " " ++ statusMessage c | c <- codes, category c /= "Success" ]

isSuccess :: Int -> Bool
isSuccess c = category c == "Success"

successCodes :: [Int] -> [Int]
successCodes codes = filter isSuccess codes


main :: IO ()
main = do
    print $ statusMessage 404
    print $ category 500
    print $ messagesFor [200, 404, 301, 500, 403]
    print $ knownOnly [200, 404, 301, 500, 403]
    print $ errorCodes [200, 404, 301, 500, 403]
    print $ errorReport [200, 404, 301, 500, 403]
    print $ successCodes [200, 404, 301, 500, 403]

{- question 3 -}
severity :: Double -> String
severity t
  | t >= 45   = "DANGER"
  | t >= 40   = "EXTREME"
  | t >= 30   = "HIGH"
  | t >= 20   = "NORMAL"
  | t >= 0    = "COOL"
  | otherwise = "FREEZING"

formatWarning :: Double -> String
formatWarning t = show t ++ "C: " ++ severity t ++ advice
  where
    advice
      | t >= 40   = " (stay indoors)"
      | t >= 30   = " (drink water)"
      | otherwise = ""

heatWarnings :: [Double] -> [String]
heatWarnings temps = [ formatWarning t | t <- temps, t >= 30 ]

extremeCount :: [Double] -> Int
extremeCount temps = length [ t | t <- temps, t >= 40 ]

averageTemp :: [Double] -> Double
averageTemp temps = sum temps / fromIntegral (length temps)

aboveAverage :: [Double] -> [Double]
aboveAverage temps = [ t | t <- temps, t > averageTemp temps ]

allSeverities :: [Double] -> [String]
allSeverities temps = map severity temps

main :: IO ()
main = do
    print $ severity 46.0
    print $ formatWarning 41.0
    print $ heatWarnings [22.5, 31.0, 41.0, 46.0, -2.0]
    print $ extremeCount [22.5, 31.0, 41.0, 46.0, -2.0]
    print $ averageTemp [22.5, 31.0, 41.0, 46.0, -2.0]
    print $ aboveAverage [22.5, 31.0, 41.0, 46.0, -2.0]
    print $ allSeverities [22.5, 31.0, 41.0, 46.0, -2.0]

{- question 4 -}
isVowel :: Char -> Bool
isVowel 'a' = True
isVowel 'e' = True
isVowel 'i' = True
isVowel 'o' = True
isVowel 'u' = True
isVowel 'A' = True
isVowel 'E' = True
isVowel 'I' = True
isVowel 'O' = True
isVowel 'U' = True
isVowel _   = False

vowelsOf :: String -> String
vowelsOf text = [ c | c <- text, isVowel c ]

countVowels :: String -> Int
countVowels text = length (vowelsOf text)

consonantsOf :: String -> String
consonantsOf text = [ c | c <- text, isLetter c, not (isVowel c) ]
  where
    isLetter ch = (ch >= 'a' && ch <= 'z') || (ch >= 'A' && ch <= 'Z')

vowelRatio :: String -> Double
vowelRatio text = fromIntegral (countVowels text) / fromIntegral letters
  where
    letters = length [ c | c <- text, c /= ' ' ]

vowelPositions :: String -> [Int]
vowelPositions text = [ i | (c, i) <- zip text [0..], isVowel c ]

vowelsViaFilter :: String -> String
vowelsViaFilter text = filter isVowel text

main :: IO ()
main = do
    print $ isVowel 'E'
    print $ vowelsOf "Haskell Is Fun"
    print $ countVowels "Haskell Is Fun"
    print $ consonantsOf "Haskell Is Fun"
    print $ vowelRatio "Haskell Is Fun"
    print $ vowelPositions "Haskell Is Fun"
    print $ vowelsViaFilter "Haskell Is Fun"

{- question 5 -}
topScores :: (Ord a, Num a) => a -> [a] -> [(a, a)]
topScores threshold xs = [ (x, x - threshold) | x <- xs, x > threshold ]

bestMargin :: (Ord a, Num a) => a -> [a] -> a
bestMargin threshold xs = maximum [ x - threshold | x <- xs, x > threshold ]

qualifierCount :: Ord a => a -> [a] -> Int
qualifierCount threshold xs = length [ x | x <- xs, x > threshold ]

grade :: (Ord a, Num a) => a -> String
grade s
  | s >= 90   = "A"
  | s >= 75   = "B"
  | s >= 50   = "C"
  | otherwise = "F"

gradesFor :: (Ord a, Num a) => [a] -> [String]
gradesFor xs = [ grade x | x <- xs ]

passFail :: Ord a => a -> [a] -> [(a, String)]
passFail threshold xs = [ (x, label x) | x <- xs ]
  where
    label s
      | s >= threshold = "PASS"
      | otherwise      = "FAIL"

totalScore :: Num a => [a] -> a
totalScore xs = foldr (+) 0 xs

main :: IO ()
main = do
    print $ topScores 50 [40, 60, 92, 75]
    print $ bestMargin 50 [40, 60, 92, 75]
    print $ qualifierCount 50 [40, 60, 92, 75]
    print $ grade 92
    print $ gradesFor [40, 60, 92, 75]
    print $ passFail 50 [40, 60, 92, 75]
    print $ totalScore [40, 60, 92, 75]

{- question 6 -}
pairings :: [a] -> [(a, a)]
pairings guests =
  [ (guests !! i, guests !! j)
  | i <- [0 .. length guests - 1]
  , j <- [i + 1 .. length guests - 1]
  ]

pairCount :: [a] -> Int
pairCount guests = length (pairings guests)

selfPairs :: [a] -> [(a, a)]
selfPairs guests = [ (g, g) | g <- guests ]

describePair :: (String, String) -> String
describePair (a, b) = a ++ " & " ++ b

pairLabels :: [String] -> [String]
pairLabels guests = [ describePair p | p <- pairings guests ]

tableAssignments :: [String] -> [String]
tableAssignments guests =
  [ "Table " ++ show n ++ ": " ++ describePair p
  | (p, n) <- zip (pairings guests) [1..] ]

announcements :: [String] -> [String]
announcements guests = map ("Announcing: " ++) (pairLabels guests)

main :: IO ()
main = do
    print $ pairings ["Ann", "Bob", "Cy"]
    print $ pairCount ["Ann", "Bob", "Cy"]
    print $ selfPairs ["Ann", "Bob", "Cy"]
    print $ describePair ("Ann", "Bob")
    print $ pairLabels ["Ann", "Bob", "Cy"]
    print $ tableAssignments ["Ann", "Bob", "Cy"]
    print $ announcements ["Ann", "Bob", "Cy"]
