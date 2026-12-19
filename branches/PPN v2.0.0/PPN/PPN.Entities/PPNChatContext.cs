using Repository.Pattern.Ef6;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using CodeFirstStoredProcsV2;
using System.Data.SqlClient;
using System.Data.Entity;


namespace PPN.Entities
{
    public partial class PPNChatContext : DataContext
    {
        static PPNChatContext()
        {
            Database.SetInitializer<PPNChatContext>(null);
        }
        public PPNChatContext() : base("Name=PPNChatContext")
        {
        }
        public ResultsList ExecSp<T>(StoredProc<T> procedure, T data)
        {
            return this.CallStoredProc<T>(procedure, data);
        }

        public ResultsList ExecSp(StoredProc procedure, IEnumerable<SqlParameter> parms = null)
        {
            return this.CallStoredProc(procedure, parms);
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
