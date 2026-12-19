using CodeFirstStoredProcs;
using PPN.Entities;
using PPN.Entities.StoredProcedures.Models;
using System.Linq;

namespace PPN.Service.ExternalLogin
{
    public interface IExternalLoginService
    {
        void UpdateExternalLogin(ref ExternalLogin_UpdateInput model);
        ExternalLogin_GetOutput GetExternalLogin(ExternalLogin_GetInput model);
    }
    public class ExternalLoginService : IExternalLoginService
    {
        private readonly PPNContextSp _ppnStoredProcs;
        public ExternalLoginService()
        {
            _ppnStoredProcs = new PPNContextSp();
        }

        public void UpdateExternalLogin(ref ExternalLogin_UpdateInput model)
        {
            var sp = new StoredProc<ExternalLogin_UpdateInput>().HasName("[Auth.ExternalLogin.Update]");
            _ppnStoredProcs.ExecSp(sp, model);
        }

        public ExternalLogin_GetOutput GetExternalLogin(ExternalLogin_GetInput model)
        {
            var sp = new StoredProc<ExternalLogin_GetInput>(typeof(ExternalLogin_GetOutput)).HasName("[Auth.ExternalLogin.Get]");
            var rl = _ppnStoredProcs.ExecSp(sp, model);
            
            return rl.ToList<ExternalLogin_GetOutput>().FirstOrDefault();
        }
    }
    
}
