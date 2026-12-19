
(function (module) {


    module.controller('PersonalDocumentsCtrl', ['$scope', 'API', '$upload', '$http', 'blockUI', 'inform', 'localStorageService', function ($scope, API, $upload, $http, blockUI, inform, localStorageService) {

        var userTimezone = new Date().getTimezoneOffset() * (-1);
        $scope.mytooltip = {
            title: "hello"
        }
        $scope.PerDocument = {
            UserDocId: '0',
            DocTypeId: '',
            DocSharedOrgs: [],
            DocumentPath: '',
            DocName: [],
            UserId: 0,
            PreviousDocTypeId:0
        };

        //if parent
        if (localStorage._UserType) {
            $scope._userType = localStorage._UserType;
        }
        var _selectedChildUserId = 0;
        var _selectedSportsId = 0;
        var _isParent = false;
        if ($scope._userType === "Parent") {
            _isParent = true;
            _selectedChildUserId = localStorageService.getSelectdChildUserId();
            _selectedSportsId = localStorage['_SelectedSportsId'];
        }
        //end if parent


        function Main($scope) {
            $scope.rootFolders = 'bob';
        }
        $scope.message = '';
        var downloadBlockUI = blockUI.instances.get('downloadBlockUI');
        var GetOrgList = function () {
            var url = "/Invitation/getmyorganizations";
            if (_isParent) {
                url = "/Invitation/getmyorganizations" + "?userId=" + _selectedChildUserId;
            }
            API.get(url, false).then(function (data) {
                //$scope.OrgList = data;
                $scope.OrgList = data.Data;
            });
        }

        var GetDocTypeList = function (isInit) {
            API.get("/DocType").then(function (data) {
                $scope.DocumentTypeList = data;
                if (isInit) {
                    $scope.PerDocument.DocTypeId = ($scope.DocumentTypeList.length > 0) ? $scope.DocumentTypeList[0].Id : '';
                }
            });
        }

        var GetDocumentList = function () {
            var url = "/Profile/GetUserDocument";
            if (_isParent) {
                url = "/Profile/GetUserDocument" + "?userId=" + _selectedChildUserId;
            }
            API.get(url).then(function (data) {
                if (data && data['Data']) {
                    $scope.DocumentList = data['Data'];
                }
            });
        };

        GetDocTypeList();
        GetDocumentList();

        //  $scope.fileUploadObj = { DoctypeId: $scope.PerDocument.DoctypeId, VisibilityMode: $scope.PerDocument.VisibilityMode };
        $scope.upload = [];
        $scope.onFileSelect = function ($files) {
            if (_isParent) {
                $scope.PerDocument.UserId = _selectedChildUserId;
            }
            $scope.saveDocument = function () {
                $scope.PerDocument.DocSharedOrgs = [];

                angular.forEach($scope.OrgList, function (data, key) {
                    if (data.DocSharedOrgs === true) {
                        $scope.PerDocument.DocSharedOrgs.push(data.Id);
                    }

                });

                for (var i = 0; i < $files.length; i++) {
                    var $file = $files[i];
                    $scope.file = $files[i];
                    $scope.PerDocument.DocName = $scope.file.name;

                    (function (index) {
                        $scope.upload[index] = $upload.upload({
                            url: apiURL + "/Profile/UploadUserDocument", // webapi url
                            method: "POST",
                            data: { fileUploadObj: $scope.PerDocument },
                            file: $file
                        }).progress(function (evt) {
                            // get upload percentage
                            console.log('percent: ' + parseInt(100.0 * evt.loaded / evt.total));
                        }).success(function (data, status, headers, config) {
                            //$("#upload-doc").modal('hide');
                            inform.add("Request successful!!", { "type": "success", "ttl": 3000 });
                            _cleanDocumentForm();
                            GetDocumentList();
                            global.slideModalShow('#DocumentUploadSlider', '.page-header', 'M');
                            $('#DocumentUploadSlider.popupSlide').removeAttr('size');
                            $scope.$emit('eventEmitedName', null);

                        }).error(function (data, status, headers, config) {
                            //file failed to upload
                            console.log(data);
                            // alert(data);
                            //   if (typeof data === 'object' && data['IsError'] === true) {
                            var html = '';
                            html += data + '<br/>';

                            inform.add(html, { "type": "danger", "ttl": 0, "html": true });
                            //    }

                        });

                    })(i);

                }
            }

            $scope.abortUpload = function (index) {
                $scope.upload[index].abort();
            }
        }
		$scope.$on('eventEmitedName', function (event, data) {
			$scope.onFileSelect(null);
			$scope.PerDocument.DocName = [];
			$scope.PerDocument.DocTypeId = '';
			angular.element(document.querySelector("#nameOfSelectedFilePlayer")).val("");
			$('nameOfSelectedFilePlayer').val(null);
        });

        GetOrgList();

        $scope.ImgUpload = function () {
            _cleanDocumentForm();

            angular.forEach($scope.OrgList, function (d, k) {
                $scope.OrgList[k].DocSharedOrgs = false;
            });

            $scope.Title = "Upload Document";
            GetDocTypeList(true);
            //$("#upload-doc").modal('show');
            global.slideModalShow('#DocumentUploadSlider', '.page-header', 'S');
        }


        $scope.DocumentUploadSliderCloseBtn = function () {
            global.slideModalShow('#DocumentUploadSlider', '.page-header', 'S');
            $('#DocumentUploadSlider.popupSlide').attr('size', '');
        };

        $scope.DocumentUploadSliderCompExp = function () {
            global.slideModalMinMax('#DocumentUploadSlider', '.page-header', 'S');

        };



        var _cleanDocumentForm = function () {

            angular.forEach($scope.OrgList, function (d, k) {
                $scope.OrgList[k].DocSharedOrgs = false;
            });


            $scope.PerDocument.DocName = '',
                $scope.message = '';

        };

        $scope.close = function () {

            _cleanDocumentForm();

        };

		function toDataUrl(url, callback) {
			var xhr = new XMLHttpRequest();
			xhr.onload = function () {
				var reader = new FileReader();
				reader.onloadend = function () {
					callback(reader.result);
				}
				reader.readAsDataURL(xhr.response);
			};
			xhr.open('GET', url);
			xhr.responseType = 'blob';
			xhr.send();
		};

		$scope.ShowDocumentBeforeDownload = function (item) {
            $scope.documentDetails = item;
			if (item.FileType != 'image/jpeg') {
				if (item.FileType == 'image/png') {
					toDataUrl($scope.documentDetails.DocumentPath, function (myBase64) {
						$scope.documentDetails.DocumentPath = myBase64;
					});
				} else {
					$scope.documentDetails.DocumentPath = $scope.documentDetails.ThumbImagePath;
				}
			};
			
			global.slideModalShow('#uploadPreviewSlider', '.page-header', 'M');
        };

        $scope.uploadPreviewSliderCloseBtn = function () {
            global.slideModalShow('#uploadPreviewSlider', '.page-header', 'M');
            $('#uploadPreviewSlider.popupSlide').attr('size', '');
        }

        $scope.uploadPreviewSliderCompExp = function () {
            global.slideModalMinMax('#uploadPreviewSlider', '.page-header', 'M');
        }



        $scope.ImageUrl = function (docId, filename) {

            downloadBlockUI.start('downloading....');
            $http({
                method: 'GET',
                cache: false,
                url: apiURL + "/Profile/DownloadUserDocument/" + docId,
                responseType: 'arraybuffer',
                headers: {
                    'Content-Type': 'application/json; charset=utf-8'
                }

            }).success(function (data, status) {
                var contentType = 'application/octet-stream';
                var success = false;
                try {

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
                    // console.log("Method failed with the following exception:");
                    // console.log(ex);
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
                                console.log("Download link method with simulated click failed with the following exception:");
                                console.log(ex);
                                downloadBlockUI.stop();
                            }
                        }

                        if (!success) {
                            // Fallback to window.location method
                            try {
                                // Use application/octet-stream when using window.location to force download                        
                                var blob = new Blob([data], { type: "application/octet-stream" });
                                var url = urlCreator.createObjectURL(blob);
                                window.location = url;
                                success = true;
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
                    window.open(baseURL, '_blank', '');
                    downloadBlockUI.stop();
                }


            }).error(function (data, status) {
                console.log("Request failed with status: " + status);
                downloadBlockUI.stop();

            });
        }

        $scope.EditDocument = function (item) {

            console.log(JSON.stringify(item));

            $scope.Title = "Update Document";
            GetDocTypeList(false);
            angular.copy(item, $scope.PerDocument);
          //  $scope.PerDocument.DoctypeId = item.DocumentTypeId;

            $scope.PerDocument.PreviousDocTypeId = item.DocTypeId;

            angular.forEach($scope.OrgList, function (d, k) {
                $scope.OrgList[k].DocSharedOrgs = false;
            });

            angular.forEach($scope.OrgList, function (obj, key) {
                angular.forEach(item.DocSharedOrgs, function (v, k) {
                    if (obj.Id == parseInt(v)) {
                        $scope.OrgList[key].DocSharedOrgs = true;

                    }
                });

            });

            //$("#update-doc").modal('show');
            global.slideModalShow('#DocumentEditSlider', '.page-header', 'M');
        };

        $scope.DocumentEditSliderCloseBtn = function () {
            global.slideModalShow('#DocumentEditSlider', '.page-header', 'M');
            $('#DocumentEditSlider.popupSlide').attr('size', '');
        };

        $scope.DocumentEditSliderCompExp = function () {

            global.slideModalMinMax('#DocumentEditSlider', '.page-header', 'M');

        };



        $scope.UpdateDocument = function () {


            $scope.PerDocument.DocSharedOrgs = [];
            angular.forEach($scope.OrgList, function (data, key) {

                if (data.DocSharedOrgs === true) {
                    $scope.PerDocument.DocSharedOrgs.push(data.Id);
                }
                else if (data.DocSharedOrgs === false) {
                    $scope.PerDocument.DocSharedOrgs.indexOf(data.Id);
                }
            });
            if (_isParent) {
                $scope.PerDocument.UserId = _selectedChildUserId;
            }


            // $scope.PerDocument.DocTypeId = ($scope.DocumentTypeList.length > 0) ? $scope.DocumentTypeList[0].Id : '';

            if ($scope.DocumentTypeList.length > 0) {
                var name = global.getMatchedPropertyByProperty($scope.DocumentTypeList, "Id", $scope.PerDocument.DocTypeId, "Value");
                $scope.PerDocument.DocTypeName = name;
            }

            API.post("/Profile/EditUserDocument", JSON.stringify($scope.PerDocument)).then(function (data) {
                //$("#update-doc").modal('hide');
                global.slideModalShow('#DocumentEditSlider', '.page-header', 'M');
                $('#DocumentEditSlider.popupSlide').removeAttr('size');
                _cleanDocumentForm();
                GetDocumentList();

            });

        };

        $scope.deleteDoc = function (docTypeId) {

            if (confirm('Do you want to delete?')) {
                var url = "/Profile/DelUserDocument/" + docTypeId;
                if (_isParent) {
                    url = "/Profile/DelUserDocument/" + docTypeId + "/" + _selectedChildUserId;
                }

                API.delete(url).then(function (r, s) {
                    GetDocumentList();
                });
            }
        }

    }]);

})(angular.module('PlayerModuleSPA'));

