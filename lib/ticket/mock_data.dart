final Map<String, Map<String, dynamic>> mockDatabase = {
  // ===============================
  // 1) จ่ายเงินแล้ว (ยังไม่เช็คอิน)
  // ===============================
  "BK20251215001": {
    "ticket_type": "E-TICKET",
    "booking": {
      "booking_id": "BK20251215001",
      "booking_date": "2025-12-15",
      "booking_name": "นายทดสอบ ระบบ",
    },
    "visitors": {
      "thai": {"adult": 2, "child": 1, "senior": 1},
      "foreigner": {"adult": 1, "child": 0, "senior": 0},
      "total": 5,
    },
    "vehicles": [
      {"type": "car", "quantity": 1},
      {"type": "motorcycle", "quantity": 2},
    ],
    "payment": {
      "status": "PAID",
      "method": "CREDIT_CARD",
      "amount": 1070,
      "currency": "THB",
      "paid_date": "2025-12-15T08:45:00",
    },
    "checkin": {"status": "NOT_CHECKED_IN", "checkin_time": null},
    "checkout": {"status": "NOT_CHECKED_OUT", "checkout_time": null},
    "validity": {
      "valid_from": "2025-12-15",
      "valid_until": "2025-12-16",
      "status": "VALID",
    },
  },

  // ===============================
  // 2) ยังไม่จ่ายเงิน
  // ===============================
  "BK20251215002": {
    "ticket_type": "E-TICKET",
    "booking": {
      "booking_id": "BK20251215002",
      "booking_date": "2025-12-16",
      "booking_name": "นางสาวทดสอบ ยังไม่จ่าย",
    },
    "visitors": {
      "thai": {"adult": 1, "child": 0, "senior": 0},
      "foreigner": {"adult": 2, "child": 1, "senior": 0},
      "total": 4,
    },
    "vehicles": [
      {"type": "car", "quantity": 1},
    ],
    "payment": {
      "status": "UNPAID",
      "method": null,
      "amount": 560,
      "currency": "THB",
      "paid_date": null,
    },
    "checkin": {"status": "NOT_CHECKED_IN", "checkin_time": null},
    "checkout": {"status": "NOT_CHECKED_OUT", "checkout_time": null},
    "validity": {
      "valid_from": "2025-12-16",
      "valid_until": "2025-12-17",
      "status": "VALID",
    },
  },

  // ===============================
  // 3) จ่ายเงินแล้ว + เช็คอินแล้ว
  // ===============================
  "BK20251215003": {
    "ticket_type": "E-TICKET",
    "booking": {
      "booking_id": "BK20251215003",
      "booking_date": "2025-12-16",
      "booking_name": "ไทย ทดสอบ",
    },
    "visitors": {
      "thai": {"adult": 1, "child": 0, "senior": 0},
      "foreigner": {"adult": 0, "child": 0, "senior": 0},
      "total": 1,
    },
    "vehicles": [
      {"type": "motorcycle", "quantity": 1},
    ],
    "payment": {
      "status": "PAID",
      "method": "CREDIT_CARD",
      "amount": 60,
      "currency": "THB",
      "paid_date": "2025-12-15T08:45:00",
    },
    "checkin": {"status": "CHECKED_IN", "checkin_time": "2025-12-16T09:10:00"},
    "checkout": {"status": "NOT_CHECKED_OUT", "checkout_time": null},
    "validity": {
      "valid_from": "2025-12-16",
      "valid_until": "2025-12-16",
      "status": "VALID",
    },
  },

  // ===============================
  // 4) หมดอายุแล้ว
  // ===============================
  "BK20251214001": {
    "ticket_type": "E-TICKET",
    "booking": {
      "booking_id": "BK20251214001",
      "booking_date": "2025-12-14",
      "booking_name": "หมดอายุ ทดสอบ",
    },
    "visitors": {
      "thai": {"adult": 2, "child": 0, "senior": 0},
      "foreigner": {"adult": 0, "child": 0, "senior": 0},
      "total": 2,
    },
    "vehicles": [
      {"type": "car", "quantity": 1},
    ],
    "payment": {
      "status": "PAID",
      "method": "CASH",
      "amount": 200,
      "currency": "THB",
      "paid_date": "2025-12-14T10:00:00",
    },
    "checkin": {"status": "NOT_CHECKED_IN", "checkin_time": null},
    "checkout": {"status": "NOT_CHECKED_OUT", "checkout_time": null},
    "validity": {
      "valid_from": "2025-12-14",
      "valid_until": "2025-12-14",
      "status": "EXPIRED",
    },
  },
};
