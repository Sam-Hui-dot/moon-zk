///|
/// Summary report for a Groth16 prove/verify run.
#derive(Debug, Eq)
pub struct ZkRunSummary {
  circuit : String
  num_wires : Int32
  num_public : Int32
  num_constraints : Int32
  witness_satisfied : Bool
  proof_verified : Bool
  public_inputs : Array[String]
}

///|
pub extend ZkRunSummary with @debug.Debug::{to_repr}

///|
pub extend ZkRunSummary with Eq::{not_equal, equal}

///|
pub fn build_run_summary(
  r1cs : R1cs,
  witness : Array[Fr],
  verified : Bool,
) -> ZkRunSummary {
  let pubs : Array[String] = []
  for x in r1cs.public_inputs(witness) {
    pubs.push(x.to_decimal())
  }
  {
    circuit: r1cs.name,
    num_wires: r1cs.num_wires,
    num_public: r1cs.num_public,
    num_constraints: r1cs.constraints.length(),
    witness_satisfied: r1cs.is_satisfied(witness),
    proof_verified: verified,
    public_inputs: pubs,
  }
}

///|
pub fn render_report_text(s : ZkRunSummary) -> String {
  let status = if s.proof_verified { "PASS" } else { "FAIL" }
  let sat = if s.witness_satisfied { "SATISFIED" } else { "UNSATISFIED" }
  let pub_str = s.public_inputs.join(", ")
  "Circuit: \{s.circuit}\nWires: \{s.num_wires} (public: \{s.num_public})\nConstraints: \{s.num_constraints}\nWitness: \{sat}\nPublic inputs: [\{pub_str}]\nGroth16 Verify: \{status}"
}

///|
pub fn render_report_markdown(s : ZkRunSummary) -> String {
  let status = if s.proof_verified { "PASS" } else { "FAIL" }
  let pub_str = s.public_inputs.join(", ")
  "| Field | Value |\n| --- | --- |\n| Circuit | `\{s.circuit}` |\n| Wires | \{s.num_wires} (public: \{s.num_public}) |\n| Constraints | \{s.num_constraints} |\n| Witness Satisfied | \{s.witness_satisfied} |\n| Public Inputs | `[\{pub_str}]` |\n| Groth16 Verify | **\{status}** |"
}

///|
pub fn render_report_json(s : ZkRunSummary) -> Json {
  let pubs : Array[Json] = []
  for p in s.public_inputs {
    pubs.push(Json::string(p))
  }
  let obj : Map[String, Json] = {
    "circuit": Json::string(s.circuit),
    "num_wires": Json::number(s.num_wires.to_double()),
    "num_public": Json::number(s.num_public.to_double()),
    "num_constraints": Json::number(s.num_constraints.to_double()),
    "witness_satisfied": Json::boolean(s.witness_satisfied),
    "proof_verified": Json::boolean(s.proof_verified),
    "public_inputs": Json::array(pubs),
  }
  Json::object(obj)
}
