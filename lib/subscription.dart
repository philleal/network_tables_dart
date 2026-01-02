class Subscription {
  int id = 0;
  String name = "";
  SubscriptionType type = SubscriptionType.string;

  Subscription(this.id, this.name, this.type);
}

enum SubscriptionType {
  unknown,
  string,
  stringArray,
  int,
  intArray,
  double,
  doubleArray,
  pose2d,
  pose3d,
  boolean,
}
