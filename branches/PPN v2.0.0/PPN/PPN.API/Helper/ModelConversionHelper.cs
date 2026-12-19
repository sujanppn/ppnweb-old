using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.Http.ModelBinding;

namespace PPN.API.Helper
{
    public class ModelConversionHelper
    {
        public List<string> GetModelErrors(ModelStateDictionary modelState)
        {
            List<string> errorList = new List<string>();
            foreach (ModelState state in modelState.Values)
            {
                foreach (var error in state.Errors)
                {
                    var err = error.ErrorMessage;
                    errorList.Add(err);
                }
            }
            return errorList;
        }
    }
}