
(function (module) {


    module.controller('DocumentsCtrl', ['$scope', '$upload', 'API', '$http', 'inform', 'blockUI', function ($scope, $upload, API, $http, inform, blockUI) {

        var userTimezone = new Date().getTimezoneOffset() * (-1);
        $scope.CoachDocument = {
            UserDocId: '0',
            DocTypeId: '',
            DocSharedOrgs: [],
            DocumentPath: '',
            DocName: ''

        };
        var downloadBlockUI = blockUI.instances.get('downloadBlockUI');

        $scope.message = '';
        var GetDocTypeList = function (isInit) {
            API.get("/DocType").then(function (data) {
                $scope.DocumentTypeList = data;
                if (isInit) {
                    $scope.CoachDocument.DocTypeId = ($scope.DocumentTypeList.length > 0) ? $scope.DocumentTypeList[0].Id : '';
                }

            });
        }

        var GetDocumentList = function () {
            API.get("/CoachProfile/GetUserDocument").then(function (data) {              
                if (data && data['Data']) {
                    $scope.DocumentList = data['Data'];
                }
            });
        }

        var GetOrgList = function () {
            API.get("/Invitation/getmyorganizations").then(function (data) {
                if (data && data['Data'])
                {
                    $scope.OrgList = data['Data'];
                }
              
            });
        }
        GetOrgList();
        $scope.upload = [];
        $scope.message = '';

        $scope.onFileSelect = function ($files) {

            $scope.saveDocument = function () {

                $scope.CoachDocument.DocSharedOrgs = [];

                angular.forEach($scope.OrgList, function (data, key) {
                    if (data.DocSharedOrgs === true) {
                        $scope.CoachDocument.DocSharedOrgs.push(data.Id);
                    }
                });

                for (var i = 0; i < $files.length; i++) {
                    var $file = $files[i];
					$scope.file = $files[i];
					$scope.CoachDocument.DocName = $scope.file.name;
                    (function (index) {
                        $scope.upload[index] = $upload.upload({
                            url: apiURL + "/CoachProfile/UploadUserDocument", // webapi url
                            method: "POST",
                            data: { fileUploadObj: $scope.CoachDocument },
                            file: $file
                        }).progress(function (evt) {
                            // get upload percentage
                            //console.log('percent: ' + parseInt(100.0 * evt.loaded / evt.total));
                        }).success(function (data, status, headers, config) {
                            $files.length = 0;
                            // $("#upload-doc").modal('hide');
                            _cleanDocumentForm();
                            GetDocumentList();
                            inform.add("Request successful!!", { "type": "success", "ttl": 3000 });

                            global.slideModalShow('#documentUploadSlider', '.page-header', 'S');
                            $('#documentUploadSlider.popupSlide').attr('size', '');

                        }).error(function (data, status, headers, config) {
                            console.log(data);
                            var html = '';
                            html += data + '<br/>';
                            inform.add(html, { "type": "danger", "ttl": 0, "html": true });
                        });
                    })(i);


                }
            }

            $scope.abortUpload = function (index) {
                $scope.upload[index].abort();
            }
        }

        $scope.abortUpload = function (index) {
            $scope.upload[index].abort();
        }


        GetDocumentList();

        $scope.ImgUpload = function () {
            $scope.CoachDocument.DocName = "";
            // $("#uploadFile").val("");

            $('input[type=file]').val("");
            angular.forEach($scope.OrgList, function (d, k) {
                $scope.OrgList[k].DocSharedOrgs = false;
            });

            _cleanDocumentForm();
            $scope.Title = "Upload Document";
            GetDocTypeList(true);
            // $("#upload-doc").modal('show');

            global.slideModalShow('#documentUploadSlider', '.page-header', 'M');

        }

        $scope.documentUploadSliderCloseBtn = function () {
            global.slideModalShow('#documentUploadSlider', '.page-header', 'M');
            $('#documentUploadSlider.popupSlide').attr('size', '');
        }

        $scope.documentUploadSliderCompExp = function () {
            global.slideModalMinMax('#documentUploadSlider', '.page-header', 'M');
        }




        var _cleanDocumentForm = function () {
			$scope.onFileSelect(null);
            $scope.CoachDocument.DocName = '';
			$scope.message = '';
			angular.element(document.querySelector("#nameOfSelectedFileFromCoachProfile")).val("");
			$('nameOfSelectedFileFromCoachProfile').val(null);

        };
        $scope.close = function () {
            _cleanDocumentForm();
        };


        $scope.EditDocument = function (item) {
            $scope.Title = "Update Document";
            //$scope.CoachDocument.DocSharedOrgs = [];
            GetDocTypeList(false);
            angular.copy(item, $scope.CoachDocument);
            $scope.CoachDocument.DoctypeId = item.DocumentTypeId;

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

            global.slideModalShow('#documentEditSlider', '.page-header', 'S');


        };

        $scope.documentEditSliderCloseBtn = function () {
            global.slideModalShow('#documentEditSlider', '.page-header', 'S');
            $('#documentEditSlider.popupSlide').attr('size', '');
        }

        $scope.documentEditSliderCompExp = function () {
            global.slideModalMinMax('#documentEditSlider', '.page-header', 'S');
        }







        $scope.UpdateDocument = function (item) {
            $scope.CoachDocument.DocSharedOrgs = [];
            angular.forEach($scope.OrgList, function (data, key) {
                if (data.DocSharedOrgs === true) {
                    $scope.CoachDocument.DocSharedOrgs.push(data.Id);
                }
                else if (data.DocSharedOrgs === false) {
                    $scope.CoachDocument.DocSharedOrgs.indexOf(data.Id);
                }
            });

            var isModelValid = true;
            if (isModelValid) {
                API.post("/CoachProfile/EditUserDocument", JSON.stringify($scope.CoachDocument)).then(function (data) {
                    // $("#update-doc").modal('hide');
                    _cleanDocumentForm();
                    GetDocumentList();

                    global.slideModalShow('#documentEditSlider', '.page-header', 'S');
                    $('#documentEditSlider.popupSlide').attr('size', '');

                });
            }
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
            //$scope.SelectedImage = item.DocumentPath;
            $scope.documentDetails = item;
			if (item.FileType != 'image/jpeg') {
				if (item.FileType == 'image/png') {
					toDataUrl($scope.documentDetails.DocumentPath, function (myBase64) {
						$scope.documentDetails.FileLocation = myBase64;
					});
				} else {
					$scope.documentDetails.FileLocation = $scope.documentDetails.ThumbImagePath;
				}
            };

            global.slideModalShow('#documentPreviewSlider', '.page-header', 'S');

        };


        $scope.ImageUrl = function (docId, filename) {
            downloadBlockUI.start('downloading....');
            $http({
                method: 'GET',
                cache: false,
                url: apiURL + "/CoachProfile/DownloadUserDocument/" + docId,
                responseType: 'arraybuffer',
                headers: {
                    'Content-Type': 'application/json; charset=utf-8'
                }

            }).success(function (data, status) {
                console.log(data);
                var contentType = 'application/octet-stream';
                var success = false;


                try {

                    if (typeof Blob !== "function") {
                        console.log("Bob !function");
                    }
                    console.log(data);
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
        }



        //  documentPreviewSlider


        $scope.documentPreviewSliderCloseBtn = function () {
            global.slideModalShow('#documentPreviewSlider', '.page-header', 'S');
            $('#documentPreviewSlider.popupSlide').attr('size', '');
        }

        $scope.documentPreviewSliderCompExp = function () {
            global.slideModalMinMax('#documentPreviewSlider', '.page-header', 'S');

        }


        $scope.deleteDoc = function (docTypeId) {

            if (confirm('Do you want to delete?')) {


                API.delete("/CoachProfile/DelUserDocument/" + docTypeId).then(function (data) {
                    GetDocumentList();

                });
            }
        }

    }]);

})(angular.module('AdminCoachModuleSPA'));
