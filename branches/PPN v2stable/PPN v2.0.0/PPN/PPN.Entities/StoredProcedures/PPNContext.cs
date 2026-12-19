#region

using System.Collections.Generic;
using System.Data.SqlClient;
using System.Threading.Tasks;
using CodeFirstStoredProcs;
using PPN.Entities.StoredProcedures;

#endregion

namespace PPN.Entities
{
    public partial class PPNContextSp : IPPNStoredProcedures
    {
        public ResultsList ExecSp<T>(StoredProc<T> procedure, T data)
        {
            return this.CallStoredProc<T>(procedure, data);
        }

        public ResultsList ExecSp(StoredProc procedure, IEnumerable<SqlParameter> parms = null)
        {
            return this.CallStoredProc(procedure, parms);
        }
        public ResultsList ExecSp(StoredProc procedure, int? commandTimeout,IEnumerable<SqlParameter> parms = null)
        {
            return this.CallStoredProc(procedure, commandTimeout, parms);
        }

        public ResultsList ExecSp<T>(StoredProc<T> procedure, int? commandTimeout, T data)
        {
            return this.CallStoredProc(procedure, commandTimeout, data);
        }
        public virtual async Task<ResultsList> ExecSpAsync<T1>(StoredProc<T1> procedure, T1 data)
        {
            return await this.CallStoredProcAsync<T1>(procedure, data);
        }

        public virtual async Task<ResultsList> ExecSpAsync(StoredProc procedure, IEnumerable<SqlParameter> parms = null)
        {
            return await this.CallStoredProcAsync(procedure, parms);
        }

        public virtual async Task<ResultsList> ExecSpAsync<T1>(StoredProc<T1> procedure, int? commandTimeout, T1 data)
        {
            return await this.CallStoredProcAsync<T1>(procedure, data);
        }
    }
}