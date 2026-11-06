// Appended to the isolated native FD client script to use its Ready input handler.
global function FDTestRun_ReadyClient
void function FDTestRun_ReadyClient()
{
    float deadline=Time()+12.0
    while(!FD_ReadyUpEnabled() && Time()<deadline) WaitFrame()
    if(!FD_ReadyUpEnabled()) throw "Native Ready input was not enabled"
    SendReadyMessage(GetLocalClientPlayer())
    print("[FD-TEST-RUN] PASS native Ready input handler")
}
