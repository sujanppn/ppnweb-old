using PPN.Entities.Models.Lookups;
using Repository.Pattern.Repositories;
using Service.Pattern;
using System.Linq;

namespace PPN.Service.Lookups
{
  
    public interface IMemberTypeService : IService<MemberType>
    {
        int GetMemberTypeIdFromConstraint(string constraintValue);
    }

    public class MemberTypeService : Service<MemberType>, IMemberTypeService
    {
        public MemberTypeService(IRepositoryAsync<MemberType> repository)
            : base(repository)
        {
        }

        public int GetMemberTypeIdFromConstraint(string constraintValue)
        {
            short memberTypeId = 0;
            switch (constraintValue)
            {
                case "PL":
                    memberTypeId = this.Query(x => x.IsActive && x.DeletedDate == null & x.MemberTypeName == "Player").Select(x => x.MemberTypeId).FirstOrDefault();
                    break;
                case "CO":
                    memberTypeId = this.Query(x => x.IsActive && x.DeletedDate == null & x.MemberTypeName == "Coach").Select(x => x.MemberTypeId).FirstOrDefault();
                    break;
                case "TM":
                    memberTypeId = this.Query(x => x.IsActive && x.DeletedDate == null & x.MemberTypeName == "Coach").Select(x => x.MemberTypeId).FirstOrDefault();
                    break;
                case "SP":
                    memberTypeId = this.Query(x => x.IsActive && x.DeletedDate == null & x.MemberTypeName == "Coach").Select(x => x.MemberTypeId).FirstOrDefault();
                    break;
                default:
                    break;
            }

            return memberTypeId;
        }
    }
    public interface IMembershipTypeService : IService<MembershipType>
    {
    }

    public class MembershipTypeService : Service<MembershipType>, IMembershipTypeService
    {
        public MembershipTypeService(IRepositoryAsync<MembershipType> repository)
            : base(repository)
        {
        }
    }

    public interface IMemberStatusService : IService<MemberStatus>
    {
    }

    public class MemberStatusService : Service<MemberStatus>, IMemberStatusService
    {
        public MemberStatusService(IRepositoryAsync<MemberStatus> repository)
            : base(repository)
        {
        }
    }



    




}
