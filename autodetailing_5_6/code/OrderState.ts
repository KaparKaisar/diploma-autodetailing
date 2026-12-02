// State pattern: тапсырыс мәртебесін басқару.
// Әр күй рұқсат етілген келесі күйлерді өзі анықтайды.

export type OrderStatus =
  | "new"
  | "accepted"
  | "in_progress"
  | "completed"
  | "cancelled"
  | "rejected";

interface OrderState {
  readonly value: OrderStatus;
  next(): OrderState;
  canTransitionTo(status: OrderStatus): boolean;
}

class BaseState implements OrderState {
  constructor(
    public readonly value: OrderStatus,
    private readonly allowed: OrderStatus[]
  ) {}

  next(): OrderState {
    return this;
  }

  canTransitionTo(status: OrderStatus): boolean {
    return this.allowed.includes(status);
  }
}

const transitions: Record<OrderStatus, OrderStatus[]> = {
  new: ["accepted", "rejected", "cancelled"],
  accepted: ["in_progress", "cancelled"],
  in_progress: ["completed", "cancelled"],
  completed: [],
  cancelled: [],
  rejected: []
};

export class Order {
  private state: OrderState;

  constructor(
    public readonly id: number,
    initialStatus: OrderStatus = "new"
  ) {
    this.state = new BaseState(initialStatus, transitions[initialStatus]);
  }

  get status(): OrderStatus {
    return this.state.value;
  }

  changeStatus(nextStatus: OrderStatus): void {
    if (!this.state.canTransitionTo(nextStatus)) {
      throw new Error(
        `Мәртебені ${this.status} күйінен ${nextStatus} күйіне өзгертуге болмайды`
      );
    }
    this.state = new BaseState(nextStatus, transitions[nextStatus]);
  }
}

// Қолдану мысалы:
// const order = new Order(101);
// order.changeStatus("accepted");
// order.changeStatus("in_progress");
// order.changeStatus("completed");
