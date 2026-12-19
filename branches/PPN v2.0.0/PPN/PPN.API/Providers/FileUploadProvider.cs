using Newtonsoft.Json;
using PPN.API.Helper;
using PPN.API.ViewModel;
using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Net;
using System.Net.Http;
using System.Threading;
using System.Threading.Tasks;
using System.Web;

namespace PPN.API.Providers
{
    public interface IFileUploadProvider
    {
        HttpResponseMessage FileUploadToPath<T>(string relativePath, string fileNameWithoutExtension, string[] allowedExtensions, HttpRequestMessage httpRequest, ref  T returnModel, int fileMaxSize = 6291456);

        void ConvertToModel<T>(string relativePath,  HttpRequestMessage httpRequest, ref T returnModel);

        IEnumerable<string> MultiPartContentParser<T>(string relativePath, string fileNameWithoutExtension, string[] allowedExtensions, HttpContent httpContent, ref  T returnModel, out string savedFileName, int fileMaxSize = 6291456);
        IEnumerable<string> MultiPartContentParser<T>(string relativePath, string[] allowedExtensions, HttpContent httpContent, ref  T returnModel, out FileInfo file, int fileMaxSize = 6291456);
        IEnumerable<string> MultiPartContentParserFileTitle(string relativePath, string fileNameWithoutExtension, string[] allowedExtensions, HttpContent httpContent, out  string fileTitle, out  string description, out string savedFileName,out int userId, int fileMaxSize = 6291456);

        IEnumerable<string> MultiPartContentParserFileWithModel(string relativePath, string fileNameWithoutExtension, string[] allowedExtensions, HttpContent httpContent, out  UserLibrarySaveViewModel model, int fileMaxSize = 6291456);
        IEnumerable<string> BracketLibraryMultiPartContentParserFileWithModel(string relativePath, string fileNameWithoutExtension, string[] allowedExtensions, HttpContent httpContent, out BracketLibrarySaveViewModel model, int fileMaxSize = 6291456);
    }

    public class FileUploadProvider: IFileUploadProvider
    {
        public MultipartProviderHelper multiPartHelper { get; set; }

        public FileUploadProvider()
        {
            multiPartHelper = new MultipartProviderHelper();
        }

        public void ConvertToModel<T>(string relativePath, HttpRequestMessage httpRequest, ref T returnModel)
        {
            var uploadedFilePath = string.Empty;
            var actualDocPath = string.Empty;
            var userDocPath = HttpContext.Current.Server.MapPath(relativePath);
            var provider = multiPartHelper.GetMultipartProvider();
            var multiPartResult = httpRequest.Content.ReadAsMultipartAsync(provider).Result;
            // On upload, files are given a generic name like "BodyPart_26d6abe1-3ae1-416a-9429-b35f15e6e5d5"
            // so this is how you can get the original file name
            var originalFileName = multiPartHelper.GetDeserializedFileName(multiPartResult.FileData.First());
            returnModel = (T)multiPartHelper.GetFormData<T>(multiPartResult);
        }

        public HttpResponseMessage FileUploadToPath<T>(string relativePath, string fileNameWithoutExtension, string[] allowedExtensions, HttpRequestMessage httpRequest, ref  T returnModel, int fileMaxSize = 6291456)
        {
            var uploadedFilePath = string.Empty;
            var actualDocPath = string.Empty;

            var userDocPath = HttpContext.Current.Server.MapPath(relativePath);
            var provider = multiPartHelper.GetMultipartProvider();
            var multiPartResult = httpRequest.Content.ReadAsMultipartAsync(provider).Result;
            // On upload, files are given a generic name like "BodyPart_26d6abe1-3ae1-416a-9429-b35f15e6e5d5"
            // so this is how you can get the original file name
            var originalFileName = multiPartHelper.GetDeserializedFileName(multiPartResult.FileData.First());
            var model = (T)multiPartHelper.GetFormData<T>(multiPartResult);
            //This is formData
            userDocPath = HttpContext.Current.Server.MapPath(relativePath);

            var extension = Path.GetExtension(originalFileName);
            if (extension != null && !allowedExtensions.Contains(extension.ToLower()))
            {
                File.Delete(multiPartResult.FileData.First().LocalFileName);
                return httpRequest.CreateResponse(HttpStatusCode.BadRequest, "File type is not allowed.");
            }
            // uploadedFileInfo object will give you some additional stuff like file length,
            // creation time, directory name, a few filesystem methods etc..
            var uploadedFileInfo = new FileInfo(multiPartResult.FileData.First().LocalFileName);
            uploadedFilePath = uploadedFileInfo.FullName;
            if (uploadedFileInfo.Length > fileMaxSize) // file size should not be greater than 6 MB
            {
                uploadedFileInfo.Delete();
                return httpRequest.CreateResponse(HttpStatusCode.BadRequest, "File size should not exceed 6 MB.");
            }

            var serverFileName = fileNameWithoutExtension + extension;
            actualDocPath = userDocPath + "/" + serverFileName;
            uploadedFileInfo.CopyTo(actualDocPath, true);

            return null;
        }

        public IEnumerable<string> MultiPartContentParser<T>(string relativePath, string fileNameWithoutExtension, string[] allowedExtensions, HttpContent httpContent, ref  T returnModel, out string savedFileName, int fileMaxSize = 6291456)
        {
            var uploadedFilePath = string.Empty;
            var actualDocPath = string.Empty;
            savedFileName = string.Empty;
            if (!httpContent.IsMimeMultipartContent())
            {
                return new List<string> {"Unsupported Media Type" };
            }
            var userDocPath = HttpContext.Current.Server.MapPath(relativePath);
            var provider = multiPartHelper.GetMultipartProvider();

            MultipartFormDataStreamProvider multiPartResult = null;
            Task.Factory.StartNew(() => multiPartResult = httpContent.ReadAsMultipartAsync(provider).Result,
                CancellationToken.None,
                TaskCreationOptions.LongRunning, // guarantees separate thread
                TaskScheduler.Default)
            .Wait();

            // On upload, files are given a generic name like "BodyPart_26d6abe1-3ae1-416a-9429-b35f15e6e5d5"
            // so this is how you can get the original file name
            var originalFileName = multiPartHelper.GetDeserializedFileName(multiPartResult.FileData.First());

            var returnModel2 = (UserLibrarySaveViewModel)multiPartHelper.GetFormData<UserLibrarySaveViewModel>(multiPartResult);
            returnModel = (T)multiPartHelper.GetFormData<T>(multiPartResult);
            //This is formData
            userDocPath = HttpContext.Current.Server.MapPath(relativePath);
            //GetMultipartProvider(userDocPath);

            var extension = Path.GetExtension(originalFileName);
            if (extension != null && !allowedExtensions.Contains(extension.ToLower()))
            {
                File.Delete(multiPartResult.FileData.First().LocalFileName);
                return new List<string>(){ "File type is not allowed."};
            }
            // uploadedFileInfo object will give you some additional stuff like file length,
            // creation time, directory name, a few filesystem methods etc..
            var uploadedFileInfo = new FileInfo(multiPartResult.FileData.First().LocalFileName);
            uploadedFilePath = uploadedFileInfo.FullName;
            if (uploadedFileInfo.Length > fileMaxSize) // file size should not be greater than 6 MB
            {
                uploadedFileInfo.Delete();
                return new List<string>() { "File size should not exceed " + fileMaxSize / (1024 * 1024) + " MB." };
            }

            savedFileName = fileNameWithoutExtension + extension;
            actualDocPath = userDocPath + "/" + savedFileName;
            var directory = Path.GetDirectoryName(actualDocPath);
            if (!Directory.Exists(directory))
            {
                Directory.CreateDirectory(directory);
            }
            uploadedFileInfo.MoveTo(actualDocPath);

            return null;
        }

        public IEnumerable<string> MultiPartContentParserFileTitle(string relativePath, string fileNameWithoutExtension, string[] allowedExtensions, HttpContent httpContent, out  string fileTitle, out  string description, out string savedFileName,out int sportsId, int fileMaxSize = 6291456)
        {
            fileTitle = "";
            description = "";
            sportsId = 0;
            var uploadedFilePath = string.Empty;
            var actualDocPath = string.Empty;
            savedFileName = string.Empty;
            if (!httpContent.IsMimeMultipartContent())
            {
                return new List<string> { "Unsupported Media Type" };
            }
            var userDocPath = HttpContext.Current.Server.MapPath(relativePath);
            var provider = multiPartHelper.GetMultipartProvider();

            MultipartFormDataStreamProvider multiPartResult = null;
            Task.Factory.StartNew(() => multiPartResult = httpContent.ReadAsMultipartAsync(provider).Result,
                CancellationToken.None,TaskCreationOptions.LongRunning, TaskScheduler.Default).Wait();
            // On upload, files are given a generic name like "BodyPart_26d6abe1-3ae1-416a-9429-b35f15e6e5d5" // so this is how you can get the original file name
            var originalFileName = multiPartHelper.GetDeserializedFileName(multiPartResult.FileData.First());
           
            foreach (var key in provider.FormData.AllKeys)
            {
                var value = provider.FormData.GetValues(key);
                switch (key)
                {
                    case "FileTitle":
                        if (value != null && value.Any())
                            fileTitle = value.FirstOrDefault();
                        break;
                }
                switch (key)
                {
                    case "Description":
                        if (value != null && value.Any())
                            description = value.FirstOrDefault();
                        break;
                }
                switch (key)
                {
                    case "SportsId":
                        if (value != null && value.Any())
                            sportsId = Convert.ToInt32(value.FirstOrDefault());
                        break;
                }
                
            }


            if (string.IsNullOrEmpty(fileTitle))
            {
                return new List<string> { "Title is required." };
            }
            if (!string.IsNullOrEmpty(description) && description.Length>2000)
            {
                return new List<string> { "The Description field cannot be longer than 2000 characters." };
            }
            if (sportsId<=0)
            {
                return new List<string> { "Sports Id is required." };
            }
           // var returnModel2 = (UploadFileViewModel)multiPartHelper.GetFormData<UploadFileViewModel>(provider);
            //returnModel = (T)multiPartHelper.GetFormData<T>(multiPartResult);
            //This is formData
            userDocPath = HttpContext.Current.Server.MapPath(relativePath);
            //GetMultipartProvider(userDocPath);

            var extension = Path.GetExtension(originalFileName);
            if (extension != null && !allowedExtensions.Contains(extension.ToLower()))
            {
                File.Delete(multiPartResult.FileData.First().LocalFileName);
                return new List<string>() { "File type is not allowed." };
            }
            // uploadedFileInfo object will give you some additional stuff like file length,
            // creation time, directory name, a few filesystem methods etc..
            var uploadedFileInfo = new FileInfo(multiPartResult.FileData.First().LocalFileName);
            uploadedFilePath = uploadedFileInfo.FullName;
            if (uploadedFileInfo.Length > fileMaxSize) // file size should not be greater than 6 MB
            {
                uploadedFileInfo.Delete();
                return new List<string>() { "File size should not exceed " + fileMaxSize / (1024 * 1024) + " MB." };
            }

            savedFileName = fileNameWithoutExtension + extension;
            actualDocPath = userDocPath + "/" + savedFileName;
            var directory = Path.GetDirectoryName(actualDocPath);
            if (!Directory.Exists(directory))
            {
                Directory.CreateDirectory(directory);
            }
            uploadedFileInfo.MoveTo(actualDocPath);

            return null;
        }

        public IEnumerable<string> MultiPartContentParser<T>(string relativePath, string[] allowedExtensions, HttpContent httpContent, ref  T returnModel, out FileInfo file, int fileMaxSize = 6291456)
        {
            var uploadedFilePath = string.Empty;
            var actualDocPath = string.Empty;
            file = null;
            if (!httpContent.IsMimeMultipartContent())
            {
                return new List<string> {"Unsupported Media Type" };
            }
            var userDocPath = HttpContext.Current.Server.MapPath(relativePath);
            var provider = multiPartHelper.GetMultipartProvider();
            var multiPartResult = httpContent.ReadAsMultipartAsync(provider).Result;
            // On upload, files are given a generic name like "BodyPart_26d6abe1-3ae1-416a-9429-b35f15e6e5d5"
            // so this is how you can get the original file name
            var originalFileName = multiPartHelper.GetDeserializedFileName(multiPartResult.FileData.First());
            returnModel = (T)multiPartHelper.GetFormData<T>(multiPartResult);
            //This is formData
            userDocPath = HttpContext.Current.Server.MapPath(relativePath);

            var extension = Path.GetExtension(originalFileName);
            if (extension != null && !allowedExtensions.Contains(extension.ToLower()))
            {
                File.Delete(multiPartResult.FileData.First().LocalFileName);
                return new List<string>() { "File type is not allowed." };
            }
            // uploadedFileInfo object will give you some additional stuff like file length,
            // creation time, directory name, a few filesystem methods etc..
            file = new FileInfo(multiPartResult.FileData.First().LocalFileName);
            uploadedFilePath = file.FullName;
            if (file.Length > fileMaxSize) // file size should not be greater than 6 MB
            {
                file.Delete();
                return new List<string>() { "File size should not exceed 6 MB." };
            }
            return null;
        }

       

        public IEnumerable<string> MultiPartContentParserFileWithModel(string relativePath, string fileNameWithoutExtension,
            string[] allowedExtensions, HttpContent httpContent, out UserLibrarySaveViewModel model, int fileMaxSize = 6291456)
        {
            model = new UserLibrarySaveViewModel();
            var uploadedFilePath = string.Empty;
            var actualDocPath = string.Empty;
          
            if (!httpContent.IsMimeMultipartContent())
            {
                return new List<string> { "Unsupported Media Type" };
            }
            var userDocPath = HttpContext.Current.Server.MapPath(relativePath);
            var provider = multiPartHelper.GetMultipartProvider();

            MultipartFormDataStreamProvider multiPartResult = null;
            Task.Factory.StartNew(() => multiPartResult = httpContent.ReadAsMultipartAsync(provider).Result,
                CancellationToken.None,
                TaskCreationOptions.LongRunning, // guarantees separate thread
                TaskScheduler.Default)
            .Wait();

            // On upload, files are given a generic name like "BodyPart_26d6abe1-3ae1-416a-9429-b35f15e6e5d5"
            // so this is how you can get the original file name
            var originalFileName = multiPartHelper.GetDeserializedFileName(multiPartResult.FileData.First());

            foreach (var key in provider.FormData.AllKeys)
            {
                var value = provider.FormData.GetValues(key);
                switch (key)
                {
                    case "FileTitle":
                        if (value != null && value.Any())
                            model.FileTitle = value.FirstOrDefault();
                        break;
                }
                switch (key)
                {
                    case "Description":
                        if (value != null && value.Any())
                            model.Description = value.FirstOrDefault();
                        break;
                }
                switch (key)
                {
                    case "SportsId":
                        if (value != null && value.Any())
                            model.SportsId = Convert.ToInt32(value.FirstOrDefault());
                        break;
                }
                switch (key)
                {
                    case "UserId":
                        if (value != null && value.Any())
                            model.UserId = Convert.ToInt32(value.FirstOrDefault());
                        break;
                }
                switch (key)
                {
                    case "OrgId":
                        if (value != null && value.Any())
                            model.OrgId = Convert.ToInt32(value.FirstOrDefault());
                        break;
                }
                switch (key)
                {
                    case "CategoryId":
                        if (value != null && value.Any())
                            model.CategoryId = Convert.ToInt32(value.FirstOrDefault());
                        break;
                }
            }


            if (string.IsNullOrEmpty(model.FileTitle))
            {
                return new List<string> { "Title is required." };
            }
            if (!string.IsNullOrEmpty(model.Description) && model.Description.Length > 2000)
            {
                return new List<string> { "The Description field cannot be longer than 2000 characters." };
            }
            if (model.SportsId <= 0)
            {
                return new List<string> { "Sports Id is required." };
            }
            userDocPath = HttpContext.Current.Server.MapPath(relativePath);
            var extension = Path.GetExtension(originalFileName);
            if (extension != null && !allowedExtensions.Contains(extension.ToLower()))
            {
                File.Delete(multiPartResult.FileData.First().LocalFileName);
                return new List<string>() { "File type is not allowed." };
            }
            // uploadedFileInfo object will give you some additional stuff like file length,
            // creation time, directory name, a few filesystem methods etc..
            var uploadedFileInfo = new FileInfo(multiPartResult.FileData.First().LocalFileName);
            uploadedFilePath = uploadedFileInfo.FullName;
            if (uploadedFileInfo.Length > fileMaxSize) // file size should not be greater than 6 MB
            {
                uploadedFileInfo.Delete();
                return new List<string>() { "File size should not exceed " + fileMaxSize / (1024 * 1024) + " MB." };
            }

            model.SavedFileName = fileNameWithoutExtension + extension;
            actualDocPath = userDocPath + "/" + model.SavedFileName;
            var directory = Path.GetDirectoryName(actualDocPath);
            if (!Directory.Exists(directory))
            {
                Directory.CreateDirectory(directory);
            }
            uploadedFileInfo.MoveTo(actualDocPath);

            return null;
        }

        // This is used only for uploading League Bracket Image purpose only. 
        // This is not for uploading player/coach perosnal profile images related task.
        public IEnumerable<string> BracketLibraryMultiPartContentParserFileWithModel(string relativePath, string fileNameWithoutExtension,
            string[] allowedExtensions, HttpContent httpContent, out BracketLibrarySaveViewModel model, int fileMaxSize = 6291456)
        {
            model = new BracketLibrarySaveViewModel();
            var uploadedFilePath = string.Empty;
            var actualDocPath = string.Empty;

            if (!httpContent.IsMimeMultipartContent())
            {
                return new List<string> { "Unsupported Media Type" };
            }
            var userDocPath = HttpContext.Current.Server.MapPath(relativePath);
            var provider = multiPartHelper.GetMultipartProvider();

            MultipartFormDataStreamProvider multiPartResult = null;
            Task.Factory.StartNew(() => multiPartResult = httpContent.ReadAsMultipartAsync(provider).Result,
                CancellationToken.None,
                TaskCreationOptions.LongRunning, // guarantees separate thread
                TaskScheduler.Default)
            .Wait();

            // On upload, files are given a generic name like "BodyPart_26d6abe1-3ae1-416a-9429-b35f15e6e5d5"
            // so this is how you can get the original file name
            var originalFileName = multiPartHelper.GetDeserializedFileName(multiPartResult.FileData.First());

            foreach (var key in provider.FormData.AllKeys)
            {
                var value = provider.FormData.GetValues(key);
                switch (key)
                {
                    case "FileTitle":
                        if (value != null && value.Any())
                            model.FileTitle = value.FirstOrDefault();
                        break;
                }
                switch (key)
                {
                    case "Description":
                        if (value != null && value.Any())
                            model.Description = value.FirstOrDefault();
                        break;
                }
                switch (key)
                {
                    case "SportsId":
                        if (value != null && value.Any())
                            model.SportsId = Convert.ToInt32(value.FirstOrDefault());
                        break;
                }
                switch (key)
                {
                    case "UserId":
                        if (value != null && value.Any())
                            model.UserId = Convert.ToInt32(value.FirstOrDefault());
                        break;
                }
                switch (key)
                {
                    case "OrgId":
                        if (value != null && value.Any())
                            model.OrgId = Convert.ToInt32(value.FirstOrDefault());
                        break;
                }
                switch (key)
                {
                    case "CategoryId":
                        if (value != null && value.Any())
                            model.CategoryId = Convert.ToInt32(value.FirstOrDefault());
                        break;
                }
                switch (key)
                {
                    case "SeasonId":
                        if (value != null && value.Any())
                            model.SeasonId = Convert.ToInt32(value.FirstOrDefault());
                        break;
                }
            }


            if (string.IsNullOrEmpty(model.FileTitle))
            {
                return new List<string> { "Title is required." };
            }
            if (!string.IsNullOrEmpty(model.Description) && model.Description.Length > 2000)
            {
                return new List<string> { "The Description field cannot be longer than 2000 characters." };
            }
            if (model.SportsId <= 0)
            {
                return new List<string> { "Sports Id is required." };
            }
            userDocPath = HttpContext.Current.Server.MapPath(relativePath);
            var extension = Path.GetExtension(originalFileName);
            if (extension != null && !allowedExtensions.Contains(extension.ToLower()))
            {
                File.Delete(multiPartResult.FileData.First().LocalFileName);
                return new List<string>() { "File type is not allowed." };
            }
            // uploadedFileInfo object will give you some additional stuff like file length,
            // creation time, directory name, a few filesystem methods etc..
            var uploadedFileInfo = new FileInfo(multiPartResult.FileData.First().LocalFileName);
            uploadedFilePath = uploadedFileInfo.FullName;
            if (uploadedFileInfo.Length > fileMaxSize) // file size should not be greater than 6 MB
            {
                uploadedFileInfo.Delete();
                return new List<string>() { "File size should not exceed " + fileMaxSize / (1024 * 1024) + " MB." };
            }

            model.SavedFileName = fileNameWithoutExtension + extension;
            actualDocPath = userDocPath + "/" + model.SavedFileName;
            var directory = Path.GetDirectoryName(actualDocPath);
            if (!Directory.Exists(directory))
            {
                Directory.CreateDirectory(directory);
            }
            uploadedFileInfo.MoveTo(actualDocPath);

            return null;
        }
    }
}