using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.IO;
using System.Security.Cryptography;
using System.Text;
using CodeFirstStoredProcs;
using PPN.Entities;
using PPN.Entities.StoredProcedures.Models.License;
using PPN.Entities.StoredProcedures.Models;
using System.Linq;
using PPN.Entities.StoredProcedures.Models.Payment;
using PPN.Entities.StoredProcedures.Models.SalesAgent;
using PPN.Entities.Helper;
using PPN.Entities.StoredProcedures.Models.User;

namespace PPN.Service.Common
{
    public interface ICommonService
    {
        void GetGeneralLookupJSONBySportsId(int sportsId, ref string lookupJSON, string lookupFor = "ALL");
        void GetGeneralLookupJSON(ref string lookupJSON, string lookupFor = "ALL");
        string EmailEncrypt(string clearText);
        string EmailDecrypt(string cipherText);
        List<Entities.StoredProcedures.Models.SalesAgent.PPNPackageModel> PPNPackageGet(PPNPackageGetInputModel model = null);
        List<CommissionTypeModel> CommissionTypeGet();
        OrgAddressDetailModel GetOrganizationAddress(int organizationId);
        BillPaymentCardDetailModel GetCardDetails(int billingAddressId);
        CardNumberModel GetCardNumber(ref CardNumber_GetInput model);
        CardNumberModel GetOrgCardNumber(ref OrgCardNumber_GetInput model);
        UserBasicInfo GetUserBasicInfoUsingEmail(string userEmail, int? organizationId);
    }
    public class CommonService : ICommonService
    {
        private readonly PPNContextSp _ppnStoredProcs;
        public CommonService() : base()
        {
            _ppnStoredProcs = new PPNContextSp();

        }
        public CardNumberModel GetCardNumber(ref CardNumber_GetInput model)
        {
            var sp = new StoredProc<CardNumber_GetInput>(typeof(CardNumberModel)).HasName("[sp.CardNumber.Get]");
            var rl = _ppnStoredProcs.ExecSp(sp, model);
            return rl.ToList<CardNumberModel>().FirstOrDefault();
        }
        public void GetGeneralLookupJSONBySportsId(int sportsId, ref string lookupJSON, string lookupFor = "ALL")
        {
            var p = new SqlParameter[3];
            p[0] = new SqlParameter("@LookupForCSV", lookupFor);
            p[1] = new SqlParameter("@LookupJSON", SqlDbType.VarChar, 88000) { Direction = ParameterDirection.Output };
            p[2] = new SqlParameter("@SportsId", sportsId);
            var sp = new StoredProc("[sp.GeneralLookupBySportsId.GetJSON]");
            _ppnStoredProcs.ExecSp(sp, p);

            lookupJSON = p[1].Value.ToString();
        }

        public void GetGeneralLookupJSON(ref string lookupJSON, string lookupFor = "ALL")
        {

            var sp = new StoredProc("[sp.GeneralLookup.GetJSON]");
            var p = new SqlParameter[2];
            p[0] = new SqlParameter("@LookupForCSV", lookupFor);
            p[1] = new SqlParameter("@LookupJSON", SqlDbType.VarChar, 88000) { Direction = ParameterDirection.Output };
            _ppnStoredProcs.ExecSp(sp, p);
            lookupJSON = p[1].Value.ToString();
        }

        public string EmailEncrypt(string clearText)
        {
            return EncryptionHelper.Encrypt(clearText);
            /* const string encryptionKey = "PpN@Sp0rts!#@";
             byte[] clearBytes = Encoding.Unicode.GetBytes(clearText);
             using (var encryptor = Aes.Create())
             {
                 var pdb = new Rfc2898DeriveBytes(encryptionKey, new byte[] { 0x49, 0x76, 0x61, 0x6e, 0x20, 0x4d, 0x65, 0x64, 0x76, 0x65, 0x64, 0x65, 0x76 });
                 encryptor.Key = pdb.GetBytes(32);
                 encryptor.IV = pdb.GetBytes(16);
                 using (var ms = new MemoryStream())
                 {
                     using (var cs = new CryptoStream(ms, encryptor.CreateEncryptor(), CryptoStreamMode.Write))
                     {
                         cs.Write(clearBytes, 0, clearBytes.Length);
                         cs.Close();
                     }
                     clearText = Convert.ToBase64String(ms.ToArray());
                 }
             }
             return clearText;*/
        }

        public string EmailDecrypt(string cipherText)
        {
            return EncryptionHelper.Decrypt(cipherText);
            /*   const string encryptionKey = "PpN@Sp0rts!#@";
               cipherText = cipherText.Replace(" ", "+");
               var cipherBytes = Convert.FromBase64String(cipherText);
               using (var encryptor = Aes.Create())
               {
                   var pdb = new Rfc2898DeriveBytes(encryptionKey, new byte[] { 0x49, 0x76, 0x61, 0x6e, 0x20, 0x4d, 0x65, 0x64, 0x76, 0x65, 0x64, 0x65, 0x76 });
                   encryptor.Key = pdb.GetBytes(32);
                   encryptor.IV = pdb.GetBytes(16);
                   using (var ms = new MemoryStream())
                   {
                       using (var cs = new CryptoStream(ms, encryptor.CreateDecryptor(), CryptoStreamMode.Write))
                       {
                           cs.Write(cipherBytes, 0, cipherBytes.Length);
                           cs.Close();
                       }
                       cipherText = Encoding.Unicode.GetString(ms.ToArray());
                   }
               }
               return cipherText;*/
        }

        public List<Entities.StoredProcedures.Models.SalesAgent.PPNPackageModel> PPNPackageGet(PPNPackageGetInputModel model = null)
        {
            if (model == null)
                model = new PPNPackageGetInputModel();
            var sp = new StoredProc<PPNPackageGetInputModel>(typeof(Entities.StoredProcedures.Models.SalesAgent.PPNPackageModel)).HasName("[sp.PPNPackage.Get]");
            var rl = _ppnStoredProcs.ExecSp(sp, model);
            return rl.ToList<Entities.StoredProcedures.Models.SalesAgent.PPNPackageModel>();
        }

        public List<CommissionTypeModel> CommissionTypeGet()
        {
            var sp = new StoredProc("[sp.CommissionType.Get]", typeof(CommissionTypeModel));
            var rl = _ppnStoredProcs.ExecSp(sp);
            return rl.ToList<CommissionTypeModel>();
        }

        public OrgAddressDetailModel GetOrganizationAddress(int organizationId)
        {
            var sp = new StoredProc("[sp.GetOrganizationAddressTemplate]", typeof(OrgAddressDetailModel));
            SqlParameter[] p = new System.Data.SqlClient.SqlParameter[1];
            p[0] = new SqlParameter("@OrganizationId", organizationId);
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            return rl.ToList<OrgAddressDetailModel>().FirstOrDefault();
        }

        public BillPaymentCardDetailModel GetCardDetails(int billingAddressId)
        {
            var sp = new StoredProc("[sp.CardDetail.Get]", typeof(BillPaymentCardDetailModel));
            var p = new SqlParameter[1];
            p[0] = new SqlParameter("@BillingAddressId", billingAddressId);
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            var data = rl.ToList<BillPaymentCardDetailModel>().FirstOrDefault();
            return data;
        }

        public CardNumberModel GetOrgCardNumber(ref OrgCardNumber_GetInput model)
        {
            var sp = new StoredProc<OrgCardNumber_GetInput>(typeof(CardNumberModel)).HasName("[sp.OrgCardNumber.Get]");
            var rl = _ppnStoredProcs.ExecSp(sp, model);
            return rl.ToList<CardNumberModel>().FirstOrDefault();
        }

        public UserBasicInfo GetUserBasicInfoUsingEmail(string userEmail, int? organizationId)
        {
            var p = new SqlParameter[2];
            p[0] = new SqlParameter("@UserEmail", userEmail);
            p[1] = new SqlParameter("@OrganizationId", organizationId);
            var sp = new StoredProc("[sp.GetUserBasicInfo]", typeof(UserBasicInfo));
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            return rl.ToList<UserBasicInfo>().FirstOrDefault();
        }
    }
}
