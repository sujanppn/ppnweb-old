using System.Collections.Generic;
using System.Data.SqlClient;
using System.Threading.Tasks;
using CodeFirstStoredProcs;

namespace PPN.Entities.StoredProcedures
{
    public interface IPPNStoredProcedures
    {

        ResultsList ExecSp<T>(StoredProc<T> procedure, T data);
        ResultsList ExecSp(StoredProc procedure, IEnumerable<System.Data.SqlClient.SqlParameter> parms = null);
        ResultsList ExecSp<T>(StoredProc<T> procedure, int? commandTimeout, T data);

        Task<ResultsList> ExecSpAsync<T1>(StoredProc<T1> procedure, T1 data);
        Task<ResultsList> ExecSpAsync(StoredProc procedure, IEnumerable<SqlParameter> parms = null);
        Task<ResultsList> ExecSpAsync<T1>(StoredProc<T1> procedure, int? commandTimeout, T1 data);
    }
}