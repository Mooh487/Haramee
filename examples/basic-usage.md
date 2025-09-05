# Basic Usage Examples

This document provides practical examples of how to interact with the Haramee counter contract.

## Table of Contents

- [Clarinet Console Examples](#clarinet-console-examples)
- [JavaScript/TypeScript Examples](#javascripttypescript-examples)
- [Common Patterns](#common-patterns)
- [Error Handling](#error-handling)

## Clarinet Console Examples

### Starting the Console

```bash
npm run console
```

### Basic Operations

```clarity
;; Get the current counter value
(contract-call? .counter get-counter)
;; Expected output: u0 (initially)

;; Increment the counter
(contract-call? .counter increment)
;; Expected output: (ok u1)

;; Check the new value
(contract-call? .counter get-counter)
;; Expected output: u1

;; Add a specific amount
(contract-call? .counter add u5)
;; Expected output: (ok u6)

;; Try to decrement
(contract-call? .counter decrement)
;; Expected output: (ok u5)
```

### Owner Operations

```clarity
;; Check who owns the contract
(contract-call? .counter get-owner)
;; Expected output: ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM (deployer)

;; Reset the counter (as owner)
(contract-call? .counter reset)
;; Expected output: (ok u0)

;; Set counter to a specific value (as owner)
(contract-call? .counter set-counter u42)
;; Expected output: (ok u42)

;; Transfer ownership to another address
(contract-call? .counter transfer-ownership 'ST1SJ3DTE5DN7X54YDH5D64R3BCB6A2AG2ZQ8YPD5)
;; Expected output: (ok ST1SJ3DTE5DN7X54YDH5D64R3BCB6A2AG2ZQ8YPD5)
```

### Testing Error Conditions

```clarity
;; Try to decrement when counter is 0
(contract-call? .counter reset)  ;; Reset to 0 first
(contract-call? .counter decrement)
;; Expected output: (err u102)

;; Try to add 0 (invalid amount)
(contract-call? .counter add u0)
;; Expected output: (err u101)

;; Try owner function as non-owner (switch to different account first)
::set_tx_sender ST1SJ3DTE5DN7X54YDH5D64R3BCB6A2AG2ZQ8YPD5
(contract-call? .counter reset)
;; Expected output: (err u100)
```

## JavaScript/TypeScript Examples

### Using Clarinet SDK in Tests

```typescript
import { Cl } from "@stacks/transactions";

// Basic increment
const incrementResult = simnet.callPublicFn("counter", "increment", [], deployer);
console.log(incrementResult.result); // (ok u1)

// Add specific amount
const addResult = simnet.callPublicFn("counter", "add", [Cl.uint(10)], deployer);
console.log(addResult.result); // (ok u11)

// Get current value
const getValue = simnet.callReadOnlyFn("counter", "get-counter", [], deployer);
console.log(getValue.result); // u11

// Owner operations
const resetResult = simnet.callPublicFn("counter", "reset", [], deployer);
console.log(resetResult.result); // (ok u0)
```

### Error Handling in TypeScript

```typescript
import { Cl } from "@stacks/transactions";

function handleCounterOperation(operation: string, ...args: any[]) {
  const result = simnet.callPublicFn("counter", operation, args, deployer);
  
  if (result.result.type === "ok") {
    console.log(`${operation} successful:`, result.result.value);
    return result.result.value;
  } else {
    const errorCode = result.result.value;
    switch (errorCode.toString()) {
      case "u100":
        console.error("Unauthorized: You don't have permission for this operation");
        break;
      case "u101":
        console.error("Invalid amount: Please provide a valid amount");
        break;
      case "u102":
        console.error("Counter at zero: Cannot decrement further");
        break;
      default:
        console.error("Unknown error:", errorCode);
    }
    return null;
  }
}

// Usage examples
handleCounterOperation("increment");
handleCounterOperation("add", Cl.uint(5));
handleCounterOperation("decrement");
```

### Batch Operations

```typescript
import { Cl } from "@stacks/transactions";

function performBatchOperations() {
  // Reset counter
  simnet.callPublicFn("counter", "reset", [], deployer);
  
  // Perform multiple increments
  for (let i = 0; i < 5; i++) {
    simnet.callPublicFn("counter", "increment", [], deployer);
  }
  
  // Add a large amount
  simnet.callPublicFn("counter", "add", [Cl.uint(100)], deployer);
  
  // Get final value
  const finalValue = simnet.callReadOnlyFn("counter", "get-counter", [], deployer);
  console.log("Final counter value:", finalValue.result);
  
  return finalValue.result;
}
```

## Common Patterns

### Safe Increment with Validation

```clarity
;; Always check current value before operations
(let ((current-value (contract-call? .counter get-counter)))
  (if (< current-value u1000000)  ;; Check if under limit
    (contract-call? .counter increment)
    (err "Counter limit reached")))
```

### Conditional Operations

```clarity
;; Only decrement if counter is above a threshold
(let ((current-value (contract-call? .counter get-counter)))
  (if (> current-value u5)
    (contract-call? .counter decrement)
    (err "Counter too low to decrement")))
```

### Ownership Transfer Pattern

```clarity
;; Safe ownership transfer with validation
(let ((current-owner (contract-call? .counter get-owner))
      (new-owner 'ST1SJ3DTE5DN7X54YDH5D64R3BCB6A2AG2ZQ8YPD5))
  (if (is-eq tx-sender current-owner)
    (contract-call? .counter transfer-ownership new-owner)
    (err "Only current owner can transfer ownership")))
```

## Error Handling

### Comprehensive Error Handling

```typescript
function safeCounterOperation(operation: string, ...args: any[]) {
  try {
    const result = simnet.callPublicFn("counter", operation, args, deployer);
    
    if (result.result.type === "ok") {
      return {
        success: true,
        value: result.result.value,
        message: `${operation} completed successfully`
      };
    } else {
      const errorCode = result.result.value.toString();
      const errorMessages = {
        "u100": "Unauthorized access - only contract owner can perform this operation",
        "u101": "Invalid input - please check your parameters",
        "u102": "Operation not allowed - counter is at zero"
      };
      
      return {
        success: false,
        error: errorCode,
        message: errorMessages[errorCode] || `Unknown error: ${errorCode}`
      };
    }
  } catch (error) {
    return {
      success: false,
      error: "EXCEPTION",
      message: `Exception occurred: ${error.message}`
    };
  }
}

// Usage
const result = safeCounterOperation("increment");
if (result.success) {
  console.log("Success:", result.message, "New value:", result.value);
} else {
  console.error("Error:", result.message);
}
```

### Retry Logic

```typescript
async function incrementWithRetry(maxRetries = 3) {
  for (let attempt = 1; attempt <= maxRetries; attempt++) {
    try {
      const result = simnet.callPublicFn("counter", "increment", [], deployer);
      
      if (result.result.type === "ok") {
        console.log(`Increment successful on attempt ${attempt}`);
        return result.result.value;
      } else {
        console.log(`Attempt ${attempt} failed with error:`, result.result.value);
        if (attempt === maxRetries) {
          throw new Error(`All ${maxRetries} attempts failed`);
        }
      }
    } catch (error) {
      console.error(`Attempt ${attempt} threw exception:`, error);
      if (attempt === maxRetries) {
        throw error;
      }
    }
    
    // Wait before retry (in real applications)
    // await new Promise(resolve => setTimeout(resolve, 1000));
  }
}
```

## Integration Examples

### Web Application Integration

```javascript
// Example for web applications using Stacks.js
import { StacksTestnet } from '@stacks/network';
import { makeContractCall, broadcastTransaction } from '@stacks/transactions';

async function incrementCounter(userSession) {
  const network = new StacksTestnet();
  
  const txOptions = {
    contractAddress: 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM',
    contractName: 'counter',
    functionName: 'increment',
    functionArgs: [],
    senderKey: userSession.loadUserData().profile.stxPrivateKey,
    network,
  };
  
  try {
    const transaction = await makeContractCall(txOptions);
    const broadcastResponse = await broadcastTransaction(transaction, network);
    console.log('Transaction broadcast:', broadcastResponse);
    return broadcastResponse;
  } catch (error) {
    console.error('Transaction failed:', error);
    throw error;
  }
}
```

These examples demonstrate the various ways to interact with the Haramee counter contract, from basic operations to advanced error handling and integration patterns.
