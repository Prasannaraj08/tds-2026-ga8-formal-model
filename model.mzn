% MERIDIAN LOGISTICS -- NIGHT SHIFT ASSIGNMENT MODEL
% Instance: FG-6A00A31F36
% Reconciled from brief Sections A-H (Section G waives Section F; Section E distractor omitted; brief governs stale data).

string: instance_id = "FG-6A00A31F36";

enum Job = {J1, J2, J3, J4, J5, J6, J7, J8, J9, J10, J11, J12, J13, J14, J15, J16, J17, J18};
enum Line = {M1, M2, M3, M4, M5, M6};

% Priority tiers: M1=1 (highest priority) ... M6=6 (lowest priority)
array[Line] of int: tier = [1, 2, 3, 4, 5, 6];

% Section A: Maximum jobs per packing line
int: max_capacity = 4;

% Section E2: Exact staffing requirement on M1
int: m1_exact_count = 2;

% Running cost per job per line (M1..M6)
array[Job, Line] of int: cost = [|
  13,  7, 11,  3, 12, 13 | % J1
   1,  8,  8,  9,  7,  9 | % J2
  12,  8, 13,  7,  1, 12 | % J3
   3, 10, 13, 10,  9, 10 | % J4
  13,  8,  9, 11, 13,  1 | % J5
   9, 10,  8,  1,  8,  9 | % J6
  13,  1, 13,  9, 12, 11 | % J7
  12,  1,  9, 13,  7, 12 | % J8
  10, 10,  2, 12, 13,  8 | % J9
  10,  1, 13,  9, 11,  7 | % J10
   8, 12, 12,  9,  8,  3 | % J11
  13,  7, 12,  7, 12,  3 | % J12
  10,  8,  9,  3, 11, 10 | % J13
   8, 11,  9, 11,  2, 12 | % J14
  11,  1, 10, 10,  9, 10 | % J15
  10,  1,  2, 10, 13, 11 | % J16
  11, 12,  3, 13, 12,  9 | % J17
  11,  7, 11,  8,  2, 11   % J18
|];

% Section B + Section G (reconciled clearances):
% Note: Section F provisionally barred J15 from M2, but Section G explicitly WAIVED Section F,
% restoring J15 eligibility to {M2, M5}.
array[Job] of set of Line: eligible = [
  {M1, M4},         % J1
  {M1, M5},         % J2
  {M2, M5},         % J3
  {M1, M2, M4, M5}, % J4
  {M1, M2, M3, M6}, % J5
  {M1, M2, M4, M5}, % J6
  {M2, M4, M5},     % J7
  {M2, M3, M4, M5}, % J8
  {M2, M3, M5, M6}, % J9
  {M2, M3, M5, M6}, % J10
  {M1, M6},         % J11
  {M3, M4, M5, M6}, % J12
  {M1, M2, M3, M4}, % J13
  {M2, M5, M6},     % J14
  {M2, M5},         % J15 (reconciled per Section G waiver)
  {M2, M3},         % J16
  {M1, M3, M4},     % J17
  {M1, M2, M5}      % J18
];

% Decision variables: assign every job to exactly one line
array[Job] of var Line: assign;

% Section A: No packing line may run more than 4 jobs (0 is permitted)
constraint forall(m in Line)(
  sum(j in Job)(bool2int(assign[j] == m)) <= max_capacity
);

% Section B + G: Eligibility clearances
constraint forall(j in Job)(
  assign[j] in eligible[j]
);

% Section C: Separations (jobs that must never share a line)
constraint assign[J18] != assign[J6];
constraint assign[J11] != assign[J13];
constraint assign[J17] != assign[J5];
constraint assign[J1]  != assign[J8];
constraint assign[J13] != assign[J8];

% Section D: Strict tier precedence (lower tier number = higher priority)
constraint tier[assign[J15]] < tier[assign[J6]];
constraint tier[assign[J4]]  < tier[assign[J11]];
constraint tier[assign[J16]] < tier[assign[J1]];
constraint tier[assign[J2]]  < tier[assign[J11]];

% Section E: Safety note ("try to use at least four lines") is explicitly a DISTRACTOR / guidance only, NOT encoded.

% Section E2: Audit staffing hard rule -- line M1 must run EXACTLY 2 jobs
constraint sum(j in Job)(bool2int(assign[j] == M1)) == m1_exact_count;

% Objective: minimize total running cost (target <= 34)
var int: objective = sum(j in Job)(cost[j, assign[j]]);
solve minimize objective;

output [
  "{\"instance\": \"", instance_id, "\", ",
  "\"objective\": ", show(objective), ", ",
  "\"assignment\": {",
  join(", ", ["\"" ++ show(j) ++ "\": \"" ++ show(assign[j]) ++ "\"" | j in Job]),
  "}}\n"
];
