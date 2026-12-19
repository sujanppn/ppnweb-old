using FluentValidation;

namespace PPN.API.Validators
{
    public abstract class BasePpnValidator<T> : AbstractValidator<T> where T : class
    {
        protected BasePpnValidator()
        {
            PostInitialize();
        }

        /// <summary>
        /// Developers can override this method in custom partial classes
        /// in order to add some custom initialization code to constructors
        /// </summary>
        protected virtual void PostInitialize()
        {
            
        }
    }
}