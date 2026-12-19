using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.IO;
using System.Linq;
using CodeFirstStoredProcs;
using PPN.Entities;
using PPN.Entities.Models.User;
using PPN.Entities.StoredProcedures.Models.Lookup;
using PPN.Entities.StoredProcedures.Models.Org;
using Repository.Pattern.Repositories;
using Service.Pattern;

namespace PPN.Service.User
{
    public interface IDocSharedWithService : IService<DocSharedWith>
    {
        bool CreateLinkToSharedDoc(int userId, int docTypeId, int requestingUserId, int orgId, out string link);
        IEnumerable<OrgPlayerDocModel> GetOrgPlayerDoc(string uri, int requestingUserId, int playerId, out string msgType, out string msgText, int? orgId = null, int? userId = null);

        OrgPlayerDocModel GetPlayerSharedDocDownloadLink(int requestingUserId, int orgPlayerDocId, out string msgType, out string msgText);

        Tuple<IEnumerable<OrgPlayerDocModel>, Pagination> GetOrgPlayerDocV2(OrgPlayerDocSpInputModel model);
    }

    public class DocSharedWithService : Service<DocSharedWith>, IDocSharedWithService
    {
        private readonly PPNContextSp _ppnStoredProcs;
        private readonly IUserDocService _userDocService;
        public DocSharedWithService(IRepositoryAsync<DocSharedWith> repository, IUserDocService userDocService)
            : base(repository)
        {
            _userDocService = userDocService;
            _ppnStoredProcs = new PPNContextSp();
        }

        private readonly StoredProc sp_CreateLink = new StoredProc("[sp.CheckIfUserPermittedToViewDoc]");

        public bool CreateLinkToSharedDoc(int userId, int docTypeId, int requestingUserId, int orgId, out string link)
        {
            //Check if requestingUser is permitted to view the doc
            var p = new SqlParameter[6];
            p[0] = new SqlParameter("@OrganizationId", orgId);
            p[1] = new SqlParameter("@RequestingUserId", requestingUserId);
            p[2] = new SqlParameter("@DocTypeId", docTypeId);
            p[3] = new SqlParameter("@UserId", userId);
            p[4] = new SqlParameter("@MsgType", SqlDbType.VarChar, 8000)
            {
                Direction = ParameterDirection.Output
            };
            p[5] = new SqlParameter("@MsgText", SqlDbType.VarChar, 8000)
            {
                Direction = ParameterDirection.Output
            };
            var rl = _ppnStoredProcs.ExecSp(sp_CreateLink, p);
            if (p[4].Value.ToString() != "OK")
            {
                link = p[5].Value.ToString();
                return false;
            }
            //Get user doc
            var userDocId = 0;
            if (int.TryParse(p[5].Value.ToString(), out userDocId))
            {
                var userDoc = _userDocService.GetById(userDocId);
                var basePath = AppDomain.CurrentDomain.BaseDirectory;
                //Copy doc physical file to temp folder
                var docFilePath = basePath + "//" + userDoc.DocumentPath;
                var tempfolder = "//TempUserDocuments//" + orgId + "//" + userDocId + DateTime.UtcNow.ToString("yyyyMMddHHmmss");
                if (!Directory.Exists(basePath + tempfolder))
                {
                    Directory.CreateDirectory(basePath + tempfolder);
                }
                File.Copy(docFilePath, basePath + tempfolder + "//" + userDoc.PhysicalDocumentName);
                //Create link to the doc and return the link
                link = tempfolder + "//" + userDoc.PhysicalDocumentName;
                return true;
            }
            link = p[5].Value.ToString();
            return false;
        }

        public IEnumerable<OrgPlayerDocModel> GetOrgPlayerDoc(string uri, int requestingUserId, int playerId, out string msgType, out string msgText, int? orgId = null, int? userId = null)
        {
            var spGetOrgPlayerDoc = new StoredProc("[sp.OrgPlayerDoc.Get]", typeof(OrgPlayerDocModel));
            var p = new SqlParameter[7];
            p[0] = new SqlParameter("@PlayerId", playerId);
            p[1] = new SqlParameter("@RequestingUserId", requestingUserId);
            p[2] = new SqlParameter("@URL", uri);
            p[3] = new SqlParameter("@MsgType", SqlDbType.VarChar, 8000)
            {
                Direction = ParameterDirection.Output
            };
            p[4] = new SqlParameter("@MsgText", SqlDbType.VarChar, 8000)
            {
                Direction = ParameterDirection.Output
            };

            p[5] = new SqlParameter("@OrganizationId", orgId);
            p[6] = new SqlParameter("@UserId", userId);

            var rl = _ppnStoredProcs.ExecSp(spGetOrgPlayerDoc, p);
            msgType = p[3].Value.ToString();
            msgText = p[4].Value.ToString();
            if (msgType != "OK")
            {
                return new List<OrgPlayerDocModel>();
            }
            return rl.ToList<OrgPlayerDocModel>();
        }

        public Tuple<IEnumerable<OrgPlayerDocModel>, Pagination> GetOrgPlayerDocV2(OrgPlayerDocSpInputModel model)
        {
            Pagination paginationItm = null;
            var sp = new StoredProc<OrgPlayerDocSpInputModel>(typeof(OrgPlayerDocModel), typeof(Pagination)).HasName("[sp.OrgPlayerDoc.Get]");
            var rl = _ppnStoredProcs.ExecSp(sp, model);
            var paginationList = rl.ToList<Pagination>();
            var orgPlayerDocModelList = rl.ToList<OrgPlayerDocModel>();
            if (paginationList.Count > 0) { paginationItm = paginationList[0]; }
            return new Tuple<IEnumerable<OrgPlayerDocModel>, Pagination>(orgPlayerDocModelList, paginationItm);
        }


        public OrgPlayerDocModel GetPlayerSharedDocDownloadLink(int requestingUserId, int orgPlayerDocId, out string msgType, out string msgText)
        {
            var spGetOrgPlayerDocPath = new StoredProc("[sp.OrgPlayerDoc.GetDocPathById]", typeof(OrgPlayerDocModel));
            var p = new SqlParameter[4];
            p[0] = new SqlParameter("@OrgPlayerDocId", orgPlayerDocId);
            p[1] = new SqlParameter("@RequestingUserId", requestingUserId);
            p[2] = new SqlParameter("@MsgType", SqlDbType.VarChar, 8000)
            {
                Direction = ParameterDirection.Output
            };
            p[3] = new SqlParameter("@MsgText", SqlDbType.VarChar, 8000)
            {
                Direction = ParameterDirection.Output
            };
            var rl = _ppnStoredProcs.ExecSp(spGetOrgPlayerDocPath, p);
            msgType = p[2].Value.ToString();
            msgText = p[3].Value.ToString();
            if (msgType != "OK")
            {
                return null;
            }
            return rl.ToList<OrgPlayerDocModel>().FirstOrDefault();
        }
    }
}
