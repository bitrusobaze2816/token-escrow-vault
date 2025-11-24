**Token Escrow Vault**

A Clarity smart contract that implements a secure, time-bound token escrow mechanism on the Stacks blockchain. The contract enables two parties to lock fungible tokens in escrow until predefined release conditions are met, ensuring trustless settlements without intermediaries.

---

**Features**

**Secure Token Escrow** — Lock tokens on behalf of a recipient with a specified release time.
**Time-Based Release** — Tokens are only transferable to the beneficiary after the escrow period ends.
**Cancelable Escrow** — Escrow creator can cancel and reclaim tokens **only before** the release time.
**Audit-Friendly Events** — Emits events for escrow creation, release, and cancellation.
**Error-Handled Execution** — Safeguards against invalid inputs, insufficient balances, or unauthorized actions.

---

**Contract Functions**

**1. `create-escrow`**

Locks a specified amount of tokens until a designated release height.
**Parameters:**

* `token` — Token contract principal
* `amount` — Amount to lock
* `beneficiary` — Address to receive the tokens
* `release-height` — Block height at which release is permitted

**2. `release-escrow`**

Transfers locked tokens to the beneficiary (only after release height).

**3. `cancel-escrow`**

Allows the creator to reclaim locked tokens **before** release height.

**4. `get-escrow`**

Reads the details of an existing escrow entry.

---

**Usage Example**

**Create Escrow**

```clarity
(token-escrow-vault.create-escrow
    token-contract
    u1000
    beneficiary-address
    u350000
)
```

**Release Escrow**

```clarity
(token-escrow-vault.release-escrow escrow-id)
```

**Cancel Escrow**

```clarity
(token-escrow-vault.cancel-escrow escrow-id)
```

---

**Events**

The contract emits the following events:

* `escrow-created`
* `escrow-released`
* `escrow-cancelled`

These events improve traceability and support off-chain indexing.

---

**Error Codes**

| Code                        | Meaning                                  |
| --------------------------- | ---------------------------------------- |
| `err-invalid-amount`        | Amount must be greater than zero         |
| `err-release-too-early`     | Attempt to release before allowed height |
| `err-not-creator`           | Caller is not the escrow creator         |
| `err-escrow-not-found`      | Escrow ID does not exist                 |
| `err-token-transfer-failed` | Token contract rejected transfer         |

---

**Testing**

You can test the contract using:

**Clarinet**
  Run:

```bash
clarinet test
```

Ensure that token principals and addresses are correctly configured in test files.

---

**Deployment**

1. Ensure you have the correct token contract principal.
2. Verify the escrow parameters (amount, release height, beneficiary).
3. Deploy using Clarity CLI or Stacks Web Wallet.

---

## **License**

This project is open-source under the **MIT License**.

---

