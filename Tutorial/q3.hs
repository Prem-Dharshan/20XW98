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

