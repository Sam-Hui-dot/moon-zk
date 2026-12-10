///|
/// Errors returned by BN254 field/curve/pairing and Groth16 operations.
#derive(Debug, Eq)
pub(all) suberror ZkError {
  InvalidFieldElement(String)
  InvalidCurvePoint(String)
  InvalidSubgroup(String)
  InvalidR1cs(String)
  InvalidZkey(String)
  UnsatisfiedConstraint(String)
  InvalidProof(String)
  InvalidJson(String)
  InvalidInput(String)
}

///|
pub extend ZkError with @debug.Debug::{to_repr}

///|
pub extend ZkError with Eq::{not_equal, equal}

///|
/// Render a human-readable error message.
pub fn error_message(err : Error) -> String {
  match err {
    ZkError::InvalidFieldElement(m) => "InvalidFieldElement: \{m}"
    ZkError::InvalidCurvePoint(m) => "InvalidCurvePoint: \{m}"
    ZkError::InvalidSubgroup(m) => "InvalidSubgroup: \{m}"
    ZkError::InvalidR1cs(m) => "InvalidR1cs: \{m}"
    ZkError::InvalidZkey(m) => "InvalidZkey: \{m}"
    ZkError::UnsatisfiedConstraint(m) => "UnsatisfiedConstraint: \{m}"
    ZkError::InvalidProof(m) => "InvalidProof: \{m}"
    ZkError::InvalidJson(m) => "InvalidJson: \{m}"
    ZkError::InvalidInput(m) => "InvalidInput: \{m}"
    _ => err.to_string()
  }
}
