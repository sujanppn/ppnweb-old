using Repository.Pattern.Repositories;
using PPN.Entities.Models.Partner;
using Service.Pattern;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace PPN.Service.Partner
{
    public interface IPartnerService : IService<Partners>
    {
    }

    public class PartnerService : Service<Partners>, IPartnerService
    {
        public PartnerService(IRepositoryAsync<Partners> repository)
            : base(repository)
        {
        }
    }

    public interface IUserContactedPartnerService : IService<PartnersContactedDetails>
    {
    }

    public class UserContactedPartnerService : Service<PartnersContactedDetails>, IUserContactedPartnerService
    {
        public UserContactedPartnerService(IRepositoryAsync<PartnersContactedDetails> repository)
            : base(repository)
        {
        }
    }


    public interface IMobileAppUpdatesModelService : IService<MobileAppUpdatesModel>
    {
    }

    public class MobileAppUpdatesModelService : Service<MobileAppUpdatesModel>, IMobileAppUpdatesModelService
    {
        public MobileAppUpdatesModelService(IRepositoryAsync<MobileAppUpdatesModel> repository)
            : base(repository)
        {
        }
    }
}
