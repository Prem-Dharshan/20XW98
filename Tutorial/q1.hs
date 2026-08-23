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

