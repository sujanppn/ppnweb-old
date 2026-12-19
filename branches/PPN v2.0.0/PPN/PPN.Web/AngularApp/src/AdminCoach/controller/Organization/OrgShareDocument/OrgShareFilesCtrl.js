(function (module) {

    module.controller('OrgShareFilesCtrl', OrgShareFilesCtrl);

    OrgShareFilesCtrl.$inject = ['$scope', 'API', '$location', '$timeout', 'blockUI', 'inform', '$upload', '$http'];

    function OrgShareFilesCtrl($scope, API, $location, $timeout, blockUI, inform, $upload, $http) {

        var _orgId = 0;
        if (localStorage._OrgId && localStorage._OrgId !== '0') {
            _orgId = parseInt(localStorage._OrgId);
        }

        $scope.viewListModel = {
            UploadedDocList: []
        };

        var editObject = null;

        var downloadBlockUI = blockUI.instances.get('downloadBlockUI');

        function init() {
            $scope.shareDocViewModel = {
                DocTypeList: [],
                Upload: [],
                DocTypeId: '',
                DocName: '',
                FileId: '',
                FilePath: '',
                SharedWithValue:'CoachOnly'
            };
            GetDocTypeList();
        }; init();

        $scope.uploadFile = uploadFile;
        $scope.OrgShareDocumentUploadSliderCloseBtn = OrgShareDocumentUploadSliderCloseBtn;

        function GetDocTypeList() {
            API.get("/DocType").then(function (data) {
                $scope.shareDocViewModel.DocTypeList = data;
                if ($scope.shareDocViewModel.DocTypeList.length > 0) {
                    $scope.shareDocViewModel.DocTypeId = $scope.shareDocViewModel.DocTypeList[0].Id;
                }
            });
        };
        function uploadFile() {
            init();
            $('#fileNameId').val("");
            global.slideModalShow('#OrgShareDocumentUploadSlider', '.page-header', 'M');
        };

        function toDataUrl(url, callback) {
            var xhr = new XMLHttpRequest();
            xhr.onload = function () {
                var reader = new FileReader();
                reader.onloadend = function () {
                    callback(reader.result);
                };
                reader.readAsDataURL(xhr.response);
            };
            xhr.open('GET', url);
            xhr.responseType = 'blob';
            xhr.send();
        };

        $scope.ShowDocumentBeforeDownload = function (item) {
            var FileType = item.Filename.split('.').pop();
			$scope.documentDetails = item;
			if (FileType != 'jpeg') {
                if (FileType == 'png') {
                    toDataUrl($scope.documentDetails.FileLocation, function (myBase64) {
                        $scope.documentDetails.FileLocation = myBase64;
                    });
                } else {
                    $scope.documentDetails.FileLocation = $scope.documentDetails.ThumbImagePath;
                }
            };

            global.slideModalShow('#orgDocumentPreviewSlider', '.page-header', 'S');

        };

        $scope.ImageUrl = function (fileId, filename) {
            downloadBlockUI.start('downloading....');
            $http({
                method: 'GET',
                cache: false,
                url: apiURL + "/Organization/GetOrgSharedFileById/" + fileId + "/" + _orgId,
                responseType: 'arraybuffer',
                headers: {
                    'Content-Type': 'application/json; charset=utf-8'
                }

            }).success(function (data, status) {
                var contentType = 'application/octet-stream';
                var success = false;


                try {

                    if (typeof Blob !== "function") {
                        console.log("Bob !function");
                    }
                    var blob = new Blob([data], { type: contentType });
                    if (navigator.msSaveBlob)
                        navigator.msSaveBlob(blob, filename);
                    else {
                        // Try using other saveBlob implementations, if available
                        var saveBlob = navigator.webkitSaveBlob || navigator.mozSaveBlob || navigator.saveBlob;
                        if (saveBlob === undefined) throw "Not supported";
                        saveBlob(blob, filename);
                    }
                    downloadBlockUI.stop();
                    success = true;
                } catch (ex) {
                    console.log("Method failed with the following exception:");
                    console.log(ex);
                    downloadBlockUI.stop();
                }
                if (!success) {

                    var urlCreator = window.URL || window.webkitURL || window.mozURL || window.msURL;
                    if (urlCreator) {
                        // Try to use a download link
                        var link = document.createElement('a');
                        if ('download' in link) {
                            // Try to simulate a click
                            try {
                                // Prepare a  URL
                                var blob = new Blob([data], { type: contentType });
                                var url = urlCreator.createObjectURL(blob);
                                link.setAttribute('href', url);
                                // Set the download attribute (Supported in Chrome 14+ / Firefox 20+)
                                link.setAttribute("download", filename);
                                // Simulate clicking the download link
                                var event = document.createEvent('MouseEvents');
                                event.initMouseEvent('click', true, true, window, 1, 0, 0, 0, 0, false, false, false, false, 0, null);
                                link.dispatchEvent(event);
                                success = true;
                                downloadBlockUI.stop();
                            } catch (ex) {
                                console.log("Download link method with simulated click failed with the following exception msg:");
                                console.log(ex);
                                downloadBlockUI.stop();
                            }
                        }

                        if (!success) {

                            // Fallback to window.location method
                            try {
                                var blob = new Blob([data.buffer], { type: 'application/zip' })
                                var url = urlCreator.createObjectURL(blob);
                                window.location = url;
                                success = true;
                                console.log('safari browser does not support download');

                                var link = document.createElement('link');
                                //link.rel = 'stylesheet';
                                link.href = url;// window.URL.createObjectURL(blob);
                                //document.body.appendChild(link);
                                downloadBlockUI.stop();

                            } catch (ex) {
                                console.log("Download link method with window.location failed with the following exception:");
                                console.log(ex);
                                downloadBlockUI.stop();
                            }
                        }

                    }
                }
                if (!success) {
                    // Fallback to window.open method
                    console.log("No methods worked for saving the arraybuffer, using last resort window.open");
                    downloadBlockUI.stop();
                    window.open(baseURL, '_blank', '');
                    //safari.self.tab.dispatchMessage("open_new_tab", url);
                }


            }).error(function (data, status) {
                console.log("Request failed with status: " + status);
                downloadBlockUI.stop();
            });
        };

        $scope.orgDocumentPreviewSliderCloseBtn = function () {
            global.slideModalShow('#orgDocumentPreviewSlider', '.page-header', 'M');
            $('#orgDocumentPreviewSlider.popupSlide').removeAttr('size');
        };

        $scope.orgDocumentPreviewSliderCompExp = function () {
            global.slideModalShow('#orgDocumentPreviewSlider', '.page-header', 'L');
        };

        function OrgShareDocumentUploadSliderCloseBtn() {
            global.slideModalShow('#OrgShareDocumentUploadSlider', '.page-header', 'M');
            $('#OrgShareDocumentUploadSlider.popupSlide').removeAttr('size');
        }



        function getUploadDoc() {
            $scope.viewListModel.UploadedDocList = [];
            API.get("/Organization/GetOrgSharedFiles/" + _orgId).then(function (data) {
                if (data && data.Data) {
                    $scope.viewListModel.UploadedDocList = data.Data;
                }
            });
		}

		$scope.getDocumentList = function () {
			getUploadDoc();
		};

        if (_orgId > 0) {
            getUploadDoc();
        }

        $scope.EditDocument = function (item) {

            //console.log(JSON.stringify(item));

            editObject = item;

            $scope.shareDocViewModel.FileId = item.FileId;
            $scope.shareDocViewModel.DocTypeId = item.DocumentTypeId;
            $scope.shareDocViewModel.FilePath = item.FileLocation;
            $scope.shareDocViewModel.SharedWithValue = item.ShareWith;
            $('#fileNameId').val(item.Filename);
            global.slideModalShow('#OrgShareDocumentUploadSlider', '.page-header', 'M');
        };

        //var files;
        //$scope.onFileSelect = function ($files) {
        //    files = $files;
        //};

        //function uploadDoc(indx) {
        //    var file = files[indx];
        //    (function (index) {
        //        $scope.upload[index] = $upload.upload({
        //            url: apiURL + "/Organization/SaveOrgSharedFile", // webapi url
        //            method: "POST",
        //            data: { DocumentTypeId: $scope.shareDocViewModel.DocTypeId },
        //            file: file
        //        }).progress(function (evt) {
        //            console.log('percent: ' + parseInt(100.0 * evt.loaded / evt.total));
        //        }).success(function (data, status, headers, config) {
        //            inform.add("Request successful!!", { "type": "success", "ttl": 3000 });
        //        }).error(function (data, status, headers, config) {
        //            var html = '';
        //            html += data + '<br/>';
        //            inform.add(html, { "type": "danger", "ttl": 0, "html": true });
        //        });
        //    })(indx);
        //};

        //function saveFile() {
        //    for (var i = 0; i < files.length; i++) {
        //        uploadDoc(i)
        //    }
        //};

        function ext(url) {
            return (url = url.substr(1 + url.lastIndexOf("/")).split('?')[0]).split('#')[0].substr(url.lastIndexOf("."))
        }

        $scope.saveDocumentWithoutFile = function (val) {


            //inputModel.UploadedBy = user.UserId;
            //inputModel.FileId = model.FileId ?? 0;
            //inputModel.Filename = model.Filename;
            //inputModel.FileLocation = model.FilePath;
            //inputModel.FileExtension = Path.GetExtension(model.FileExtension);
            //inputModel.OrganizationId = model.OrganizationId;
            //inputModel.DocumentTypeId = model.DocumentTypeId;
            //inputModel.ShareWith = model.ShareWith;


            (function (index) {
                var sendToData = {
                    DocumentTypeId: $scope.shareDocViewModel.DocTypeId,
                    OrganizationId: _orgId,
                    IsOverrideDoc: false,
                    FileId: $scope.shareDocViewModel.FileId,
                    FilePath: editObject.FileLocation,
                    Filename: editObject.FileName,
                    ShareWith: $scope.shareDocViewModel.SharedWithValue,
                    FileExtension: ext(editObject.FileLocation)
                };

              //  console.log(JSON.stringify(sendToData));

                API.post("/Organization/UpdateOrgSharedFile", sendToData).then(function (data) {
                    getUploadDoc();
                    $scope.OrgShareDocumentUploadSliderCloseBtn();
                });

                //$scope.upload[index] = $upload.upload({
                //    url: apiURL + "/Organization/SaveOrgSharedFile", // webapi url
                //    method: "POST",
                //    data: sendToData
                //}).progress(function (evt) {
                //    // get upload percentage
                //    console.log('percent: ' + parseInt(100.0 * evt.loaded / evt.total));
                //}).success(function (data, status, headers, config) {
                //    getUploadDoc();
                //    inform.add("Request successful!!", { "type": "success", "ttl": 3000 });
                //    $scope.OrgShareDocumentUploadSliderCloseBtn();
                //}).error(function (data, status, headers, config) {
                //    var html = '';
                //    for (var i = 0; i < data['Message'].length; i++) {
                //        html += data['Message'][i].Value + '<br/>';
                //    }
                //    inform.add(html, { "type": "danger", "ttl": 0, "html": true });
                //});
            })(1);
        };

        $scope.deleteDoc = function (item) {

            if (confirm('Are you sure want to delete?')) {
                API.delete('/Organization/DeleteOrgSharedFile?FileId=' + item.FileId + '&OrganizationId=' + _orgId).then(function (data) {
                    getUploadDoc();
                });
            }
        };

        $scope.files = null;
        $scope.upload = [];
        $scope.onFileSelect = function ($files) {
            $scope.files = $files;
            $scope.saveDocument = function () {
                var isOverrideDoc = false;
                var fileId = 0;
                var sendToModel = {};

                if ($scope.shareDocViewModel.FileId && $files.length > 0) {
                    isOverrideDoc = true;
                    fileId = $scope.shareDocViewModel.FileId;

                    sendToModel.DocumentTypeId = $scope.shareDocViewModel.DocTypeId;
                    sendToModel.OrganizationId = _orgId;
                    sendToModel.IsOverrideDoc = isOverrideDoc;
                    sendToModel.FileId = fileId;
                    sendToModel.FilePath = $scope.shareDocViewModel.FilePath;

                } else {
                    sendToModel.DocumentTypeId = $scope.shareDocViewModel.DocTypeId;
                    sendToModel.OrganizationId = _orgId;
                }
                sendToModel.ShareWith = $scope.shareDocViewModel.SharedWithValue;
                //var sendToModel = {
                //    DocumentTypeId: $scope.shareDocViewModel.DocTypeId,
                //    OrganizationId: _orgId,
                //    IsOverrideDoc: isOverrideDoc,
                //    FileId: fileId,
                //    FilePath: (fileId > 0) ? $scope.shareDocViewModel.FilePath : "",
                //};

                for (var i = 0; i < $files.length; i++) {
                    var $file = $files[i];
                    $scope.file = $files[i];
                    (function (index) {

                        $scope.upload[index] = $upload.upload({
                            url: apiURL + "/Organization/SaveOrgSharedFile", // webapi url
                            method: "POST",
                            data: sendToModel,
                            file: $file
                        }).progress(function (evt) {
                            // get upload percentage
                           // console.log('percent: ' + parseInt(100.0 * evt.loaded / evt.total));
                        }).success(function (data, status, headers, config) {
                            getUploadDoc();

                            $scope.files = null;
                            $files = [];
                            inform.add("Request successful!!", { "type": "success", "ttl": 3000 });

                            $scope.OrgShareDocumentUploadSliderCloseBtn();
                        }).error(function (data, status, headers, config) {
                            var html = '';
                            for (var i = 0; i < data['Message'].length; i++) {
                                html += data['Message'][i].Value + '<br/>';
                            }
                            inform.add(html, { "type": "danger", "ttl": 0, "html": true });
                        });

                    })(i);
                }
            }
            $scope.abortUpload = function (index) {
                $scope.upload[index].abort();
            }
        };
    };

})(angular.module('AdminCoachModuleSPA'));