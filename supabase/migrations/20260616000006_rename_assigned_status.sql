-- Corrige o valor do enum: 'assigned' → 'car_assigned' (alinha com specs 007/008/009)
ALTER TYPE request_status RENAME VALUE 'assigned' TO 'car_assigned';
