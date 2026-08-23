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

