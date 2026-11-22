"""Verify the handout's arithmetic and PDF geometry; optionally render all pages.

Requires NumPy and PyMuPDF. Run from any directory. Generated files go into
ignored build/ and preview/ directories beside this script.
"""
from __future__ import annotations

import argparse
import hashlib
import json
import math
import re
import unicodedata
from pathlib import Path

import numpy as np
import pymupdf


HERE = Path(__file__).resolve().parent
ROOT = HERE.parent.parent


def check_arithmetic():
    # Independently form full 4-state systems, retaining absorbing terminals.
    gamma = 0.9
    p_safe = np.array([[0, 1, 0, 0], [0, 0, 1, 0],
                       [0, 0, 1, 0], [0, 0, 0, 1]], dtype=float)
    p_risky = p_safe.copy()
    p_risky[0] = [0, 0, 0.8, 0.2]
    r_safe, r_risky = np.array([-1, 8, 0, 0]), np.array([6, 8, 0, 0])
    safe = np.linalg.solve(np.eye(4) - gamma * p_safe, r_safe)
    risky = np.linalg.solve(np.eye(4) - gamma * p_risky, r_risky)
    np.testing.assert_allclose(safe, [6.2, 8, 0, 0])
    np.testing.assert_allclose(risky, [6, 8, 0, 0])

    def action_returns(v):
        return np.vstack((r_safe + gamma * p_safe @ v,
                          r_risky + gamma * p_risky @ v))

    def optimal_backup(v):
        return action_returns(v).max(axis=0)

    # Recover policy values from action values, including stochastic policies.
    mixture_values = {}
    for safe_weight in (0.0, 0.25, 0.5, 1.0):
        p_pi = safe_weight * p_safe + (1 - safe_weight) * p_risky
        r_pi = safe_weight * r_safe + (1 - safe_weight) * r_risky
        v_pi = np.linalg.solve(np.eye(4) - gamma * p_pi, r_pi)
        q_pi = action_returns(v_pi)
        np.testing.assert_allclose(
            safe_weight * q_pi[0] + (1 - safe_weight) * q_pi[1], v_pi)
        mixture_values[str(safe_weight)] = float(v_pi[0])
    np.testing.assert_allclose(action_returns(risky)[:, 0], [6.2, 6])
    assert risky[0] == 6 and action_returns(risky)[:, 0].max() > risky[0]
    np.testing.assert_allclose(action_returns(safe).max(axis=0), safe)

    v = np.zeros(4)
    history = [v.tolist()]
    for expected in ([6, 8, 0, 0], [6.2, 8, 0, 0], [6.2, 8, 0, 0]):
        v = optimal_backup(v)
        np.testing.assert_allclose(v, expected)
        history.append(v.tolist())
    assert np.argmax(action_returns(np.array(history[1]))[:, 0]) == 0

    # Selected state backups must immediately reuse the changed successor.
    inplace = np.zeros(4)
    inplace[1] = optimal_backup(inplace)[1]
    inplace[0] = optimal_backup(inplace)[0]
    np.testing.assert_allclose(inplace, safe)
    starved = np.zeros(4)
    for _ in range(20):
        starved[0] = optimal_backup(starved)[0]
    assert starved[0] == 6 and starved[0] < safe[0]
    assert action_returns(risky)[0, 0] > risky[0]
    np.testing.assert_allclose(optimal_backup(safe), safe)

    # Greedy-then-evaluate once equals T for arbitrary vectors, not just V0.
    rng = np.random.default_rng(6)
    max_mpi_error = 0.0
    for v in [np.zeros(4), *rng.uniform(-10, 10, size=(50, 4))]:
        q = action_returns(v)
        policy = np.argmax(q, axis=0)
        p_pi = np.stack([p_safe[s] if policy[s] == 0 else p_risky[s]
                         for s in range(4)])
        r_pi = np.where(policy == 0, r_safe, r_risky)
        mpi = r_pi + gamma * p_pi @ v
        error = float(np.max(np.abs(mpi - optimal_backup(v))))
        max_mpi_error = max(max_mpi_error, error)
        np.testing.assert_allclose(mpi, optimal_backup(v), atol=1e-12)

    # New-iterate stopping certificate; loop reaches the bound with equality.
    for discount, expected_sweeps in ((0.9, 44), (0.99, 459)):
        sweeps = math.ceil(math.log(0.01) / math.log(discount))
        assert sweeps == expected_sweeps
        assert discount ** sweeps <= 0.01 < discount ** (sweeps - 1)
        for k in range(12):
            old = (1 - discount ** k) / (1 - discount)
            new = 1 + discount * old
            true_error = abs(new - 1 / (1 - discount))
            bound = discount * abs(new - old) / (1 - discount)
            assert true_error <= bound + 1e-10

    # One-state primal/dual feasibility, objective agreement, total occupancy.
    occupancy = 1 / (1 - gamma)
    assert math.isclose(occupancy, 1 + gamma * occupancy)
    assert math.isclose(occupancy, 10)
    return {"safe_values": safe.tolist(), "risky_values": risky.tolist(),
            "vi_history": history, "inplace_first_sweep": inplace.tolist(),
            "v_from_q_safe_mixture_weights": mixture_values,
            "risky_policy_start_q_safe_risky": action_returns(risky)[:, 0].tolist(),
            "mpi_max_error_51_vectors": max_mpi_error,
            "cyclic_one_percent_sweeps": {"0.9": 44, "0.99": 459},
            "one_state_primal_dual_objective": occupancy}


def check_pdf(render):
    pdf = pymupdf.open(HERE.parent / "MDPS_BOARD_NOTES.pdf")
    assert len(pdf) == 14, f"Expected 14 pages, got {len(pdf)}"
    details = []
    if render:
        (HERE / "preview").mkdir(exist_ok=True)
    for i, page in enumerate(pdf):
        assert abs(page.rect.width - 595.276) < 1
        assert abs(page.rect.height - 841.89) < 1
        text = page.get_text()
        assert re.search(rf"\b{i + 1}\.\s", text), f"Missing numbered heading on page {i + 1}"
        assert "Lecture 1" in text, f"Missing source footer on page {i + 1}"
        assert len(text) > 400, f"Unexpectedly empty page {i + 1}"
        spans = [s for b in page.get_text("dict")["blocks"] if "lines" in b
                 for line in b["lines"] for s in line["spans"] if s["text"].strip()]
        assert all(8 < s["bbox"][0] < s["bbox"][2] < page.rect.width - 8
                   and 8 < s["bbox"][1] < s["bbox"][3] < page.rect.height - 8
                   for s in spans), f"Text outside page bounds on page {i + 1}"
        body_spans = [s for s in spans if 75 < s["bbox"][1] < 770]
        details.append({"page": i + 1, "characters": len(text),
                        "body_bottom_pt": round(max(s["bbox"][3] for s in body_spans), 1),
                        "text_spans": len(spans)})
        if render:
            page.get_pixmap(matrix=pymupdf.Matrix(1.5, 1.5)).save(
                HERE / "preview" / f"page_{i + 1:02d}.png")

    # Enforce the user's specific placement correction in the actual output.
    assert "iterative policy evaluation" not in pdf[4].get_text().lower()
    assert "repeated evaluation" in pdf[5].get_text().lower()
    assert "Synchronous VI algorithm" in pdf[5].get_text()
    assert "Policy iteration: the class algorithm" in pdf[9].get_text()
    assert "Stop when" in pdf[9].get_text()
    assert "OPTIONAL" in pdf[12].get_text() and "OPTIONAL" in pdf[13].get_text()
    normalized = [re.sub(r"\s+", " ", unicodedata.normalize("NFKC", p.get_text()))
                  for p in pdf]
    assert "state value, and action value" in normalized[1]
    assert "Bellman expectation equation for" in normalized[1]
    assert "Compute V from Q using the policy" in normalized[1]
    assert "Bellman expectation equation for" in normalized[2]
    assert "Bellman optimality equation for" in normalized[2]
    assert "risky outcome split, not a state" in normalized[2]
    assert len(pdf[2].get_drawings()) > 15, "Expected a vector MDP diagram on page 3"
    assert "Bellman expectation equations: matrix form" in normalized[3]
    assert "Bellman expectation backup: fixed policy" in normalized[5]
    assert "Bellman optimality backup: value iteration" in normalized[5]
    return details


def check_backups():
    baseline_path = ROOT / ".cache/week06-tex/backup_hashes.json"
    if not baseline_path.exists():
        return "Initial-build baseline unavailable; compare backups with version control."
    baseline = json.loads(baseline_path.read_text(encoding="utf-8-sig"))
    for item in baseline:
        path = Path(item["path"])
        assert path.exists(), f"Backup removed: {path}"
        actual = hashlib.sha256(path.read_bytes()).hexdigest()
        assert actual.lower() == item["sha256"].lower(), f"Backup changed: {path}"
    return f"All {len(baseline)} original Week 6 files match their pre-build SHA256 hashes."


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--render", action="store_true")
    args = parser.parse_args()
    report = {"arithmetic": check_arithmetic(), "pages": check_pdf(args.render),
              "backups": check_backups(), "status": "passed"}
    (HERE / "build").mkdir(exist_ok=True)
    (HERE / "build/verification.json").write_text(json.dumps(report, indent=2) + "\n")
    print(json.dumps(report, indent=2))


if __name__ == "__main__":
    main()
