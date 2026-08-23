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

