/* 
Booking Model
This is what a booking abject is.

It has these properties:
-id
-address
*/

class Booking {
  final String address;
  final String id;
  final double payment;
  final String ownerId;

  Booking(this.address, this.id, this.payment, this.ownerId);
}
