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

