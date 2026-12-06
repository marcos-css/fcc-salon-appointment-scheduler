#! /bin/bash

PSQL="psql --username=freecodecamp --dbname=salon -t --no-align -c"

MAIN_MENU(){

  if [[ $1 ]]
    then
      echo -e "\n$1"
  fi
  SERVICIOS=$($PSQL "SELECT * FROM services ORDER BY service_id asc;" )
  echo "$SERVICIOS" | while IFS=" | " read ID NOMBRE
  do 
    echo "$ID) $NOMBRE"
  done

  read SERVICE_ID_SELECTED

  if [[ ! $SERVICE_ID_SELECTED =~ ^[0-9]+$ ]]
    then
    MAIN_MENU "No se encontro el servicio seleccionado, vuelva a ingresar el ID del servicio"
  else
    SERVICE_NAME=$($PSQL "SELECT name from services WHERE service_id = '$SERVICE_ID_SELECTED';")
    if [[ -z $SERVICE_NAME ]]
      then
        MAIN_MENU "No se encontro el servicio seleccionado, vuelva a ingresar el ID del servicio"
    else
    
      echo "Ingresa tu número de telefono"
      read CUSTOMER_PHONE
      PHONE_NUMBER=$($PSQL "SELECT phone FROM customers WHERE phone = '$CUSTOMER_PHONE';")
      
      #si el numero no existe, le pedimos el nombre e insertamos nombre y telefono
      if [[ -z $PHONE_NUMBER ]]
        then
          echo "Parece que eres nuevo, registra tu nombre"
          read CUSTOMER_NAME
          echo $($PSQL "INSERT INTO customers(phone, name) VALUES ('$CUSTOMER_PHONE', '$CUSTOMER_NAME')")
      else
        CUSTOMER_NAME=$($PSQL "select name from customers where phone = '$PHONE_NUMBER'")
      fi

      CUSTOMER_ID=$($PSQL "select customer_id from customers WHERE phone = '$PHONE_NUMBER'")
      echo "Ingresa la hora para tu cita"
      read SERVICE_TIME

      echo $($PSQL "INSERT INTO appointments(customer_id, service_id, time) VALUES ('$CUSTOMER_ID', '$SERVICE_ID_SELECTED', '$SERVICE_TIME')")

      if [[ $? -eq 0 ]] 
        then
        echo "I have put you down for a $SERVICE_NAME at $SERVICE_TIME, $CUSTOMER_NAME."
      fi  
    fi
  fi

}

MAIN_MENU


