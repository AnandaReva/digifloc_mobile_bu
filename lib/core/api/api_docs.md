# API CALL EXAMPLE:


final response = await ApiSsoService().process(
  processName: "Login",
  params: {"username": "dsfsf", "password": "123"},
);

final mainResponse = await ApiMainService().process(
  processName: "GetPondList",
  params: {"unit_id": "123"},
);
