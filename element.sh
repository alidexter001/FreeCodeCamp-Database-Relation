#! /bin/bash

PSQL="psql -X -q --username=freecodecamp --dbname=periodic_table -t --no-align -c"

if [[ -z $1 ]]
then
  echo "Please provide an element as an argument."
  exit
fi

RESULT=$($PSQL "
  SELECT
    elements.atomic_number || '|' ||
    elements.name || '|' ||
    elements.symbol || '|' ||
    types.type || '|' ||
    TRIM(TRAILING '.' FROM TRIM(TRAILING '0' FROM properties.atomic_mass::text)) || '|' ||
    properties.melting_point_celsius || '|' ||
    properties.boiling_point_celsius
  FROM elements
  INNER JOIN properties USING(atomic_number)
  INNER JOIN types USING(type_id)
  WHERE elements.atomic_number::text = '$1'
     OR LOWER(elements.symbol) = LOWER('$1')
     OR LOWER(elements.name) = LOWER('$1')
")

if [[ -z $RESULT ]]
then
  echo "I could not find that element in the database."
  exit
fi

IFS='|' read -r ATOMIC_NUMBER NAME SYMBOL TYPE MASS MELTING BOILING <<< "$RESULT"

echo "The element with atomic number $ATOMIC_NUMBER is $NAME ($SYMBOL). It's a $TYPE, with a mass of $MASS amu. $NAME has a melting point of $MELTING celsius and a boiling point of $BOILING celsius."
