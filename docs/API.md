# API Documentation

This document provides detailed API documentation for the Haramee smart contracts.

## Counter Contract

The Counter contract (`contracts/counter.clar`) provides a simple but comprehensive counter implementation with ownership controls.

### Contract Address

- **Devnet**: `ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM.counter`
- **Testnet**: TBD
- **Mainnet**: TBD

### Data Variables

#### `counter`
- **Type**: `uint`
- **Initial Value**: `u0`
- **Description**: Stores the current counter value

#### `contract-owner`
- **Type**: `principal`
- **Initial Value**: `tx-sender` (deployer)
- **Description**: Stores the contract owner's principal

### Constants

#### Error Codes

| Constant | Value | Description |
|----------|-------|-------------|
| `ERR_UNAUTHORIZED` | `u100` | Caller is not authorized to perform this action |
| `ERR_INVALID_AMOUNT` | `u101` | Invalid amount provided |
| `ERR_COUNTER_AT_ZERO` | `u102` | Cannot decrement when counter is zero |

### Public Functions

#### `increment()`

Increments the counter by 1.

**Parameters**: None

**Returns**: `(response uint uint)`
- **Success**: `(ok new-counter-value)`
- **Failure**: Never fails

**Access**: Public (anyone can call)

**Example**:
```clarity
(contract-call? .counter increment)
;; Returns: (ok u1) if counter was 0
```

#### `decrement()`

Decrements the counter by 1, only if the current value is greater than 0.

**Parameters**: None

**Returns**: `(response uint uint)`
- **Success**: `(ok new-counter-value)`
- **Failure**: `(err u102)` if counter is already 0

**Access**: Public (anyone can call)

**Example**:
```clarity
(contract-call? .counter decrement)
;; Returns: (ok u4) if counter was 5
;; Returns: (err u102) if counter was 0
```

#### `add(amount)`

Adds a specific amount to the counter.

**Parameters**:
- `amount` (uint): The amount to add (must be > 0)

**Returns**: `(response uint uint)`
- **Success**: `(ok new-counter-value)`
- **Failure**: `(err u101)` if amount is 0

**Access**: Public (anyone can call)

**Example**:
```clarity
(contract-call? .counter add u10)
;; Returns: (ok u15) if counter was 5
;; Returns: (err u101) if amount is u0
```

#### `reset()`

Resets the counter to 0. Only the contract owner can call this function.

**Parameters**: None

**Returns**: `(response uint uint)`
- **Success**: `(ok u0)`
- **Failure**: `(err u100)` if caller is not the owner

**Access**: Owner only

**Example**:
```clarity
(contract-call? .counter reset)
;; Returns: (ok u0) if called by owner
;; Returns: (err u100) if called by non-owner
```

#### `set-counter(new-value)`

Sets the counter to a specific value. Only the contract owner can call this function.

**Parameters**:
- `new-value` (uint): The new counter value

**Returns**: `(response uint uint)`
- **Success**: `(ok new-value)`
- **Failure**: 
  - `(err u100)` if caller is not the owner
  - `(err u101)` if new-value exceeds maximum uint

**Access**: Owner only

**Example**:
```clarity
(contract-call? .counter set-counter u42)
;; Returns: (ok u42) if called by owner
;; Returns: (err u100) if called by non-owner
```

#### `transfer-ownership(new-owner)`

Transfers ownership of the contract to a new principal. Only the current owner can call this function.

**Parameters**:
- `new-owner` (principal): The new owner's principal

**Returns**: `(response principal uint)`
- **Success**: `(ok new-owner)`
- **Failure**: 
  - `(err u100)` if caller is not the current owner
  - `(err u101)` if new-owner is the same as current owner

**Access**: Owner only

**Example**:
```clarity
(contract-call? .counter transfer-ownership 'ST1SJ3DTE5DN7X54YDH5D64R3BCB6A2AG2ZQ8YPD5)
;; Returns: (ok ST1SJ3DTE5DN7X54YDH5D64R3BCB6A2AG2ZQ8YPD5) if successful
;; Returns: (err u100) if called by non-owner
```

### Read-Only Functions

#### `get-counter()`

Returns the current counter value.

**Parameters**: None

**Returns**: `uint`
- The current counter value

**Access**: Public (anyone can call)

**Example**:
```clarity
(contract-call? .counter get-counter)
;; Returns: u42 (if counter is 42)
```

#### `get-owner()`

Returns the current contract owner.

**Parameters**: None

**Returns**: `principal`
- The current owner's principal

**Access**: Public (anyone can call)

**Example**:
```clarity
(contract-call? .counter get-owner)
;; Returns: ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM
```

### Private Functions

#### `is-owner()`

Internal function to check if the current transaction sender is the contract owner.

**Parameters**: None

**Returns**: `bool`
- `true` if `tx-sender` is the owner
- `false` otherwise

**Access**: Private (internal use only)

### Usage Patterns

#### Basic Counter Operations

```clarity
;; Get current value
(contract-call? .counter get-counter)

;; Increment
(contract-call? .counter increment)

;; Add specific amount
(contract-call? .counter add u5)

;; Decrement (if possible)
(contract-call? .counter decrement)
```

#### Owner Operations

```clarity
;; Reset counter (owner only)
(contract-call? .counter reset)

;; Set specific value (owner only)
(contract-call? .counter set-counter u100)

;; Transfer ownership (owner only)
(contract-call? .counter transfer-ownership 'ST1SJ3DTE5DN7X54YDH5D64R3BCB6A2AG2ZQ8YPD5)
```

#### Error Handling

```clarity
;; Handle potential errors
(match (contract-call? .counter decrement)
  success (print "Decremented successfully")
  error (if (is-eq error u102)
          (print "Counter is already at zero")
          (print "Unknown error")))
```

### Security Considerations

1. **Access Control**: Owner-only functions are properly protected
2. **Input Validation**: All inputs are validated before processing
3. **Integer Overflow**: Clarity prevents integer overflow automatically
4. **Reentrancy**: Not applicable (no external calls)

### Gas Costs

Approximate gas costs for each function:

| Function | Read Cost | Write Cost |
|----------|-----------|------------|
| `get-counter()` | ~1,000 | N/A |
| `get-owner()` | ~1,000 | N/A |
| `increment()` | ~1,000 | ~5,000 |
| `decrement()` | ~1,000 | ~5,000 |
| `add()` | ~1,000 | ~5,000 |
| `reset()` | ~1,000 | ~5,000 |
| `set-counter()` | ~1,000 | ~5,000 |
| `transfer-ownership()` | ~1,000 | ~5,000 |

*Note: Actual costs may vary based on network conditions and transaction complexity.*
