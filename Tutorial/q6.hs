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
