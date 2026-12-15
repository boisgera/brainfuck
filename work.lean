/--
data structure (this is a "docstring")
-/
structure Data where
  n : Nat
  tab : Array UInt8

#check Data

def d : Data := { n := 0, tab := List.toArray [0, 1, 2, 3, 4] }

#eval d -- { n := 0, tab := #[0, 1, 2, 3, 4] }

def Data.right (d : Data) : Data :=
  { n := d.n + 1, tab := d.tab } --Décalage vers la droite

def Data.left (d : Data) : Data :=
  if d.n > 0 then
    { n := d.n - 1 , tab := d.tab } --Décalage vers la gauche
  else --Dans le cas où est déjà au bord à gauche de la liste on ne bouge pas le compteur
    d

#eval Data.right d
-- { n := 1, tab := #[0, 1, 2, 3, 4] }
#eval Data.left (Data.right d)
-- { n := 0, tab := #[0, 1, 2, 3, 4] }

#eval d.right
-- { n := 1, tab := #[0, 1, 2, 3, 4] }

#eval d.right.left
-- { n := 0, tab := #[0, 1, 2, 3, 4] }

#eval d |> Data.right |> Data.left
-- { n := 0, tab := #[0, 1, 2, 3, 4] }

#eval d |>.right |>.left
-- { n := 0, tab := #[0, 1, 2, 3, 4] }

def Data.incr (d : Data) : Data :=
  let t := d.tab --On récupère les données
  let i := d.n
  let a := t.getD i 0 /-On lit la case avec, si la case n'est pas valide(trop loin
  dans le tableau), on suppose qu'on a un 0-/
  let new := t.setIfInBounds i (a + 1) --Puis on affecte la valeur augmentée de 1
  { n := i ,tab := new }

#eval Data.incr d
-- { n := 0, tab := #[1, 1, 2, 3, 4] }

def Data.decr(d:Data) :Data :=
  let t:=d.tab --On récupère les données
  let i:=d.n
  let a:=t.getD i 0 /-On lit la case avec, si la case n'est pas valide(trop loin
  dans le tableau), on suppose qu'on a un 0-/

  let new:= t.setIfInBounds i (a-1) --Puis on affecte la valeur augmentée de 1

  let new_d := {n:=  i , tab:=  new}
  new_d

#eval Data.decr (Data.right d)
--{ n := 1, tab := #[0, 0, 2, 3, 4] }

#eval (0 : UInt8) - 1 -- 255
#eval (255 : UInt8) + 1 -- 0


def Hex.code (n : UInt8) : String := --fonction de transformation d'un entier en un hexadécimal
  let transformation (n : UInt8) : String :=--fonction auxiliaire qui transforme les caractères entier en caractères héxadécimaux
    match n with
    | 10 => "a"
    | 11 => "b"
    | 12 => "c"
    | 13 => "d"
    | 14 => "e"
    | 15 => "f"
    |  _ =>  s!"{n}"
  let calcul (n : UInt8) : String := --fonction auxiliaire qui fait la transformation totale
    let (r2, r1) := (n / 16, n % 16)
    s!"{transformation r2}{transformation r1}"
  calcul n

#eval Hex.code 211 -- "d3"
#eval Hex.code 255 -- "ff"
#eval Hex.code 127 -- "7f"

#eval (d.tab).size

#check String.join
-- String.join (l : List String) : String

#check String.intercalate
-- String.intercalate (s : String) : List String → String

#eval " - ".intercalate ["1", "2", "3"]
-- "1 - 2 - 3"

def Data.toString (data : Data) : String :=
  let hex_codes : Array String := data.tab.map Hex.code
  " ".intercalate (hex_codes.toList.modify data.n (fun x => s!"[{x}]"))

#eval d.incr.right.incr.right |>.toString
-- "01 02 [02 ] 03"

def Data.toString' (d : Data) : String := Id.run do
  let size := d.tab.size
  let mut parts := []
  for i in 0...(size-1) do
    let s := Hex.code d.tab[i]!
    let s := if i = d.n then s!"[{s}]" else s
    parts := s :: parts
  return " ".intercalate parts.reverse

#eval d.incr.right.incr.right |>.toString'
-- "01 02 [02] 03"

abbrev DataM := StateM Data

-- DataM α = Data → (α × Data)

/-
def Data.right (d : Data) : Data :=
  { n := d.n + 1, tab := d.tab }
-/

def right' : DataM Unit := fun (data : Data) =>
  ((), Data.right data) -- ((), data.right)

#check modify -- get "+"" set

def right : DataM Unit := modify Data.right
def left : DataM Unit := modify Data.left
def incr : DataM Unit := modify Data.incr
def decr : DataM Unit := modify Data.decr

-- Equivalent of d.incr.right.incr.right in DataM Unit?

def f : DataM Unit := do
  incr
  right
  incr
  right

def f' : DataM Unit := do
  for _ in 0...2 do
    incr ; right

#eval d
-- { n := 0, tab := #[0, 1, 2, 3, 4] }

-- Apply f transformation to d?
def d' : Unit × Data := f.run d

#eval ((f.run) d).2
-- { n := 2, tab := #[1, 2, 2, 3, 4] }
