_Thread_local void *shared_thread_local;
void *read_shared_thread_local(void) { return shared_thread_local; }
