import { describe, expect, it } from "vitest";

const accounts = simnet.getAccounts();
const deployer = accounts.get("deployer")!;
const wallet1 = accounts.get("wallet_1")!;
const wallet2 = accounts.get("wallet_2")!;

/*
  The test below is an example. To learn more, read the testing documentation here:
  https://docs.hiro.so/stacks/clarinet-js-sdk
*/

describe("Counter Contract Tests", () => {
  describe("Initial State", () => {
    it("should have counter initialized to 0", () => {
      const result = simnet.callReadOnlyFn("counter", "get-counter", [], deployer);
      expect(result.result).toBeUint(0);
    });

    it("should have deployer as initial owner", () => {
      const result = simnet.callReadOnlyFn("counter", "get-owner", [], deployer);
      expect(result.result).toBePrincipal(deployer);
    });
  });

  describe("Increment Function", () => {
    it("should increment counter by 1", () => {
      const result = simnet.callPublicFn("counter", "increment", [], deployer);
      expect(result.result).toBeOk(Cl.uint(1));
      
      // Verify counter value
      const counterValue = simnet.callReadOnlyFn("counter", "get-counter", [], deployer);
      expect(counterValue.result).toBeUint(1);
    });

    it("should allow multiple increments", () => {
      // Increment multiple times
      simnet.callPublicFn("counter", "increment", [], deployer);
      simnet.callPublicFn("counter", "increment", [], deployer);
      const result = simnet.callPublicFn("counter", "increment", [], deployer);
      
      expect(result.result).toBeOk(Cl.uint(3));
    });

    it("should allow any user to increment", () => {
      const result = simnet.callPublicFn("counter", "increment", [], wallet1);
      expect(result.result).toBeOk(Cl.uint(1));
    });
  });

  describe("Decrement Function", () => {
    it("should decrement counter when value > 0", () => {
      // First increment to have a value > 0
      simnet.callPublicFn("counter", "increment", [], deployer);
      simnet.callPublicFn("counter", "increment", [], deployer);
      
      const result = simnet.callPublicFn("counter", "decrement", [], deployer);
      expect(result.result).toBeOk(Cl.uint(1));
    });

    it("should fail to decrement when counter is 0", () => {
      const result = simnet.callPublicFn("counter", "decrement", [], deployer);
      expect(result.result).toBeErr(Cl.uint(102)); // ERR_COUNTER_AT_ZERO
    });

    it("should allow any user to decrement", () => {
      // First increment
      simnet.callPublicFn("counter", "increment", [], deployer);
      
      const result = simnet.callPublicFn("counter", "decrement", [], wallet1);
      expect(result.result).toBeOk(Cl.uint(0));
    });
  });

  describe("Add Function", () => {
    it("should add specified amount to counter", () => {
      const result = simnet.callPublicFn("counter", "add", [Cl.uint(5)], deployer);
      expect(result.result).toBeOk(Cl.uint(5));
      
      // Verify counter value
      const counterValue = simnet.callReadOnlyFn("counter", "get-counter", [], deployer);
      expect(counterValue.result).toBeUint(5);
    });

    it("should fail when adding 0", () => {
      const result = simnet.callPublicFn("counter", "add", [Cl.uint(0)], deployer);
      expect(result.result).toBeErr(Cl.uint(101)); // ERR_INVALID_AMOUNT
    });

    it("should allow large additions", () => {
      const result = simnet.callPublicFn("counter", "add", [Cl.uint(1000000)], deployer);
      expect(result.result).toBeOk(Cl.uint(1000000));
    });
  });

  describe("Reset Function (Owner Only)", () => {
    it("should reset counter to 0 when called by owner", () => {
      // First add some value
      simnet.callPublicFn("counter", "add", [Cl.uint(10)], deployer);
      
      const result = simnet.callPublicFn("counter", "reset", [], deployer);
      expect(result.result).toBeOk(Cl.uint(0));
      
      // Verify counter is 0
      const counterValue = simnet.callReadOnlyFn("counter", "get-counter", [], deployer);
      expect(counterValue.result).toBeUint(0);
    });

    it("should fail when called by non-owner", () => {
      const result = simnet.callPublicFn("counter", "reset", [], wallet1);
      expect(result.result).toBeErr(Cl.uint(100)); // ERR_UNAUTHORIZED
    });
  });

  describe("Set Counter Function (Owner Only)", () => {
    it("should set counter to specified value when called by owner", () => {
      const result = simnet.callPublicFn("counter", "set-counter", [Cl.uint(42)], deployer);
      expect(result.result).toBeOk(Cl.uint(42));
      
      // Verify counter value
      const counterValue = simnet.callReadOnlyFn("counter", "get-counter", [], deployer);
      expect(counterValue.result).toBeUint(42);
    });

    it("should fail when called by non-owner", () => {
      const result = simnet.callPublicFn("counter", "set-counter", [Cl.uint(100)], wallet1);
      expect(result.result).toBeErr(Cl.uint(100)); // ERR_UNAUTHORIZED
    });
  });

  describe("Transfer Ownership Function", () => {
    it("should transfer ownership when called by current owner", () => {
      const result = simnet.callPublicFn("counter", "transfer-ownership", [Cl.principal(wallet1)], deployer);
      expect(result.result).toBeOk(Cl.principal(wallet1));
      
      // Verify new owner
      const newOwner = simnet.callReadOnlyFn("counter", "get-owner", [], deployer);
      expect(newOwner.result).toBePrincipal(wallet1);
    });

    it("should fail when called by non-owner", () => {
      const result = simnet.callPublicFn("counter", "transfer-ownership", [Cl.principal(wallet2)], wallet1);
      expect(result.result).toBeErr(Cl.uint(100)); // ERR_UNAUTHORIZED
    });

    it("should fail when transferring to same owner", () => {
      const result = simnet.callPublicFn("counter", "transfer-ownership", [Cl.principal(deployer)], deployer);
      expect(result.result).toBeErr(Cl.uint(101)); // ERR_INVALID_AMOUNT
    });

    it("should allow new owner to perform owner functions", () => {
      // Transfer ownership to wallet1
      simnet.callPublicFn("counter", "transfer-ownership", [Cl.principal(wallet1)], deployer);
      
      // New owner should be able to reset
      const result = simnet.callPublicFn("counter", "reset", [], wallet1);
      expect(result.result).toBeOk(Cl.uint(0));
      
      // Old owner should not be able to reset
      const failResult = simnet.callPublicFn("counter", "reset", [], deployer);
      expect(failResult.result).toBeErr(Cl.uint(100)); // ERR_UNAUTHORIZED
    });
  });
});
