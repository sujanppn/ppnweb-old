using System;
using System.Collections.Generic;
using System.Data.SqlClient;
using System.Linq;
using PPN.Entities;
using PPN.Entities.StoredProcedures.Models;
using CodeFirstStoredProcs;
using PPN.Entities.Models.Notification;
using System.Text;

namespace PPN.Service.Common
{
    public interface ICommonSystemAndJobService
    {
        List<OrgAdminUserId> GetOrgAdmins(int organizationId);
        MessageTemplateSpModel GetMessageTemplateByName(string name, int orgId = 0);
        string GetOrganizationAddressTemplate(int? orgId, string apiUrl = "");
        OrgAddressDetailModel GetOrganizationAddress(int organizationId);
        void LogPaymentErrors(PaymentLog model);
    }
    public class CommonSystemAndJobService : ICommonSystemAndJobService
    {
        private readonly PPNContextSp _ppnStoredProcs;

        public CommonSystemAndJobService()
        {
            _ppnStoredProcs = new PPNContextSp();

        }
        public List<OrgAdminUserId> GetOrgAdmins(int organizationId)
        {
            var sp = new StoredProc("[sp.GetOrgAdminUserIds]", typeof(OrgAdminUserId));
            var p = new SqlParameter[1];
            p[0] = new SqlParameter("@OrganizationId", organizationId);
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            var data = rl.ToList<OrgAdminUserId>().ToList();
            return data;
        }

        public MessageTemplateSpModel GetMessageTemplateByName(string name, int orgId = 0)
        {
            var sp = new StoredProc("[sp.MessageTemplate.Get]", typeof(MessageTemplateSpModel));
            var p = new SqlParameter[2];
            p[0] = new SqlParameter("@OrganizationId", orgId);
            p[1] = new SqlParameter("@TemplateName", name);
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            
            var messageTemplate=rl.ToList<MessageTemplateSpModel>().FirstOrDefault();
            if (messageTemplate != null && !String.IsNullOrEmpty(messageTemplate.Body))
            {
                if (messageTemplate.Body.Contains("%PPNAddressTemplate%"))
                {
                    var p1 = new SqlParameter[1];
                    p1[0] = new SqlParameter("@TemplateName", "PPNAddressTemplate");
                    var r2 = _ppnStoredProcs.ExecSp(sp, p1);
                    var messageTemplate2 = r2.ToList<MessageTemplateSpModel>().FirstOrDefault();
                    if (messageTemplate2 != null)
                    {
                        messageTemplate.Body = messageTemplate.Body.Replace("%PPNAddressTemplate%",messageTemplate2.Body);
                    }
                }
                if (messageTemplate.Body.Contains("%POWEREDBY%"))
                {
                    var p2 = new SqlParameter[1];
                    p2[0] = new SqlParameter("@TemplateName", "PPNPoweredBy");
                    var r2 = _ppnStoredProcs.ExecSp(sp, p2);

                    var messageTemplate2 = r2.ToList<MessageTemplateSpModel>().FirstOrDefault();
                    if (messageTemplate2 != null)
                    {
                        messageTemplate.Body = messageTemplate.Body.Replace("%POWEREDBY%", messageTemplate2.Body);
                    }
                }
            }

            return messageTemplate;
        }

        public string GetOrganizationAddressTemplate(int? orgId, string apiUrl="")
        {
            var sbMessage = new StringBuilder();

            var orgAddressTemplate = this.GetMessageTemplateByName("OrgAddressTemplate", orgId ?? 0);
            sbMessage.Append(orgAddressTemplate.Body);
            if (orgId != null)
            {
                OrgAddressDetailModel orgAddressInfo = this.GetOrganizationAddress(orgId.Value); //_addressService.Query(x => x.OrganizationId == orgId && x.DeletedDate == null).Include(x => x.StateProvince).Include(x => x.OrganizationInfo).Select().FirstOrDefault();
                if (orgAddressInfo != null)
                {
                    string orgLogo = string.Empty;
                    if (!string.IsNullOrEmpty(orgAddressInfo.ProfilePhoto))
                    {
                        orgLogo = string.Format("{0}{1}", apiUrl, orgLogo);
                    }
                    sbMessage.Replace("%ORGNAME%", orgAddressInfo.OrganizationName);
                    sbMessage.Replace("%ORGADDRESS%", orgAddressInfo.Address1);
                    sbMessage.Replace("%ORGCITY%", string.IsNullOrEmpty(orgAddressInfo.City) ? string.Empty : orgAddressInfo.City);
                    sbMessage.Replace("%ORGSTATE%", string.IsNullOrEmpty(orgAddressInfo.StateName) ? string.Empty : ", " + orgAddressInfo.StateName);
                    sbMessage.Replace("%ORGZIPCODE%", string.IsNullOrEmpty(orgAddressInfo.ZipCode) ? string.Empty : orgAddressInfo.ZipCode);
                    sbMessage.Replace("%ORGPHONENUMBER%", string.IsNullOrEmpty(orgAddressInfo.PhoneNumber) ? string.Empty : orgAddressInfo.PhoneNumber);
                    sbMessage.Replace("%ORGEMAIL%", string.IsNullOrEmpty(orgAddressInfo.Email) ? string.Empty : orgAddressInfo.Email);
                    sbMessage.Replace("%ORGLOGOSRC%", string.IsNullOrEmpty(orgAddressInfo.ProfilePhoto) ? string.Empty : orgLogo);
                }
            }

            return sbMessage.ToString();
        }
        public OrgAddressDetailModel GetOrganizationAddress(int organizationId)
        {
            var sp = new StoredProc("[sp.GetOrganizationAddressTemplate]", typeof(OrgAddressDetailModel));
            SqlParameter[] p = new System.Data.SqlClient.SqlParameter[1];
            p[0] = new SqlParameter("@OrganizationId", organizationId);
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            return rl.ToList<OrgAddressDetailModel>().FirstOrDefault();
        }
        public void LogPaymentErrors(PaymentLog model)
        {
            var sp = new StoredProc<PaymentLog>().HasName("[sp.UpdatePaymentErrorLog]");
            _ppnStoredProcs.ExecSp(sp, model);
        }
    }
}
