using System;
using System.Linq;
using System.Threading.Tasks;
using PPN.Entities.Models;
using Repository.Pattern.Repositories;
using Service.Pattern;

namespace PPN.Service
{
    public interface IVerifyTokenService : IService<VerifyToken>
    {
        bool CheckTokenValidity(int userId, Guid token, int tokenType);
        Task SetTokenAsInactiveAsync(int userId, Guid token);
        string GenerateInviteToken(int userId, int tokenType, DateTime issuedDate, DateTime expireDate);
    }

    public class VerifyTokenService : Service<VerifyToken>, IVerifyTokenService
    {
        public VerifyTokenService(IRepositoryAsync<VerifyToken> repository)
            : base(repository)
        {
        }

        public bool CheckTokenValidity(int userId, Guid token, int tokenType)
        {
            var currTime = DateTime.UtcNow;
            var userToken = Query(x => x.IsActive && x.UserId == userId && x.TokenCode == token && x.TokenType == tokenType && x.IssuedDate < currTime && x.ExpiredDate >= currTime).Select().FirstOrDefault();
            if (userToken != null)
            {
                return true;
            }
            return false;
        }
        public Task SetTokenAsInactiveAsync(int userId, Guid token)
        {
            Task task = Task.Factory.StartNew(() =>
                {
                    var userToken = Query(x => x.IsActive && x.UserId == userId && x.TokenCode == token).Select().FirstOrDefault();
                    if (userToken != null)
                    {
                        userToken.IsActive = false;
                        Update(userToken);
                    }
                });
            
            return task;
        }

        public string GenerateInviteToken(int userId, int tokenType, DateTime issuedDate, DateTime expireDate)
        {
            var verifyToken = new VerifyToken();
            verifyToken.CreatedDate = DateTime.UtcNow;
            verifyToken.ExpiredDate = expireDate;
            verifyToken.IsActive = true;
            verifyToken.IssuedDate = issuedDate;
            verifyToken.TokenCode = Guid.NewGuid();
            verifyToken.TokenType = tokenType;
            verifyToken.UserId = userId;
            Insert(verifyToken);
            return verifyToken.TokenCode.ToString();
        }
    }

}
