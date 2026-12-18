# Interview practice

Predict the next observation before running a command. Practice these without opening a solution.

1. A client receives 502 and the backend reports healthy. Produce three independent observations that narrow the failure.
2. A deployment check fails, yet users receive 200. Decide whether a rollback is warranted and explain your evidence.
3. A storage alarm fires while disk activity is flat. Compare the rule, its data source and a separate measurement.
4. An unattended recovery attempt did nothing. Identify which safety checks could have stopped it.

## Technical questions

1. **What does the proxy add?** It accepts client connections and forwards HTTP to a private service, giving a separate observation point.
2. **How does Compose locate the backend?** Services on a shared user-defined bridge receive DNS aliases. The proxy resolves the service name within its namespace.
3. **Why avoid a fixed IP?** Recreation can assign a new endpoint. Runtime resolution refreshes cached addresses.
4. **Can Nginx start while the backend is down?** A variable upstream defers resolution until request time. A literal name resolved at startup can block configuration loading.
5. **502 or 504?** A 502 signals a failed or invalid upstream exchange. A 504 indicates a gateway timeout.
6. **Why check the response body?** An unrelated listener or default site may return 200.
7. **What does curl exit zero tell you?** The transfer succeeded. Without fail options even a 502 may yield zero.
8. **How do you distinguish a refused connection from a timeout?** Refusal indicates active rejection. Timeout means the operation exceeded its deadline. Inspect curl and gateway logs together.
9. **Why inspect stopped containers?** Exit code, OOM status and timestamps can disappear on recreation.
10. **Why does backend health stay green during a network fault?** Its local probe can reach loopback even when the proxy has no path.
11. **What does nginx -t miss?** It checks syntax and file access but cannot establish application correctness.
12. **What happens on reload?** The master loads configuration, starts new workers and lets old workers drain when successful.
13. **How do you identify a port owner?** Use ss and Docker port metadata. Visibility may be limited by permissions and namespace.
14. **What does directory execute mean?** Search permission permits traversal. Reading a file also requires search permission on its parent path.
15. **What does 600 grant?** Read and write for the owner only under ordinary mode-bit rules.
16. **Why compare df and du?** Filesystem counters include allocations outside the scanned tree and deleted files that remain open.
17. **Is low free RAM an outage?** Linux caches files. Check available RAM, swap activity and pressure before diagnosing exhaustion.
18. **What does load average include?** Runnable tasks and tasks in uninterruptible sleep, often waiting on I/O.
19. **What limits retry storms?** A consecutive failure threshold, a cooldown, a capped budget and an exclusive lock.
20. **Why is Docker access sensitive?** A rootful daemon can mount host paths for a caller and grant effective host administration.
21. **Why use a timer with a oneshot?** The timer schedules a finite job. The service records its exit status and the journal captures its output.
22. **How do you verify recovery?** Recheck through the client path, match the body and confirm service state and fresh logs.
23. **Why keep raw logs out of Git?** They may include internal identifiers, request secrets and paths. Publish reviewed excerpts.
24. **What does a passed offline test prove?** It validates logic against specific controlled inputs. Live engine behavior requires integration tests.
