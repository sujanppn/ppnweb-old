
(function (module) {


    module.controller('PlayerContractCtrl', ['$scope', 'API', '$upload', '$http', 'inform', 'blockUI', 'FileService',
        function ($scope, API, $upload, $http, inform, blockUI, FileService) {

            $scope.ContractDocument = {
                ContractId: 0,
                Notes: '',
                DocName: ''
            };
            $scope.ListOfPlayerContract = [];
            $scope.contractId = 0;

            var commonBlock = blockUI.instances.get('commonBlockUI');

            var _cleanContractDocumentForm = function () {

                $scope.ContractDocument.DocName = '';
                $scope.message = '';
            };

            var getPlayerContractList = function () {

                API.get("/OrgPlayer/GetMyActiveContract").then(function (data) {

                    if (data.Data) {
                        $scope.ListOfPlayerContract = data.Data;
                        //  alert(JSON.stringify($scope.ListOfPlayerContract));
                    }


                });
            };

            getPlayerContractList();
            $scope.upload = [];

            $scope.onFileSelect = function ($files) {

                $scope.saveContactDocument = function () {

                    commonBlock.start('Requesting...');

                    for (var i = 0; i < $files.length; i++) {
                        var $file = $files[i];
                        $scope.file = $files[i];
                        $scope.ContractDocument.ContractId = $scope.contractId;
                        // alert(JSON.stringify($scope.ContractDocument));
                        (function (index) {
                            $scope.upload[index] = $upload.upload({
                                url: apiURL + "/OrgPlayer/UploadContractDocFile", // webapi url
                                method: "POST",
                                data: { fileUploadObj: $scope.ContractDocument },
                                file: $file
                            }).progress(function (evt) {
                                // get upload percentage
                                //  console.log('percent: ' + parseInt(100.0 * evt.loaded / evt.total));
                            }).success(function (data, status, headers, config) {
                                //$("#upload-doc").modal('hide');
                                console.log('Successfuly Uploaded');
                                inform.add("Request successful!!", { "type": "success", "ttl": 3000 });

                                commonBlock.stop();
                                _cleanContractDocumentForm();
                                // global.slideModalShow('#DocumentUploadSlider', '.page-header', 'M');
                                // $('#DocumentUploadSlider.popupSlide').removeAttr('size');

                            }).error(function (data, status, headers, config) {
                                //file failed to upload

                                if (typeof data === 'object' && data['IsError'] === true) {
                                    var html = '';
                                    for (var i = 0; i < data['Message'].length; i++) {
                                        html += data['Message'][i].Value + '<br/>';
                                    }
                                    inform.add(html, { "type": "danger", "ttl": 0, "html": true });
                                }
                                commonBlock.stop();

                            });

                        })(i);

                    }
                }

                $scope.abortUpload = function (index) {
                    $scope.upload[index].abort();
                }
            }

            //if (contract && contract.ContractTypeId && contract.ContractName) {
            //    FileService.download("/organization/GetOrgContractTypeGetFile/" + contract.ContractTypeId, contract.ContractName + '.pdf');
            //}

            var downloadFile = function (url, filename) {
                $http({
                    method: 'GET',
                    cache: false,
                    url: apiURL + url,
                    responseType: 'arraybuffer',
                    headers: {
                        'Content-Type': 'application/json; charset=utf-8',
                        'Authorization': 'bearer ' + localStorage._Token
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

                        success = true;
                    } catch (ex) {
                        // console.log("Method failed with the following exception:");
                        // console.log(ex);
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

                                } catch (ex) {
                                    console.log("Download link method with simulated click failed with the following exception:");
                                    console.log(ex);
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
                                } catch (ex) {
                                    console.log("Download link method with window.location failed with the following exception:");
                                    console.log(ex);
                                }
                            }

                        }
                    }
                    if (!success) {
                        // Fallback to window.open method
                        console.log("No methods worked for saving the arraybuffer, using last resort window.open");
                        window.open(baseURL, '_blank', '');
                    }

                }).error(function (data, status) {
                    console.log("Request failed with status: " + status);
                });
            }


            $scope.DocumentDownloadUrl = function (docId) {

                if (docId) {
                    FileService.download("/OrgPlayer/DownloadUserContract/" + docId, docId + '.pdf');
                }
            };

            //$scope._viewContractDoc = function (item) {

            //    item = {
            //        "UserDocId": 130,
            //        "DocTypeId": 2,
            //        "DocumentTypeName": "Academic Certificate",
            //        "DocName": "Annual (1) (1).pdf",
            //        "DocumentPath": "http://localhost:4017/UserDocuments/mjordan/3ca15c47-c022-4cf9-bb5c-d3e075ec4882.pdf",
            //        "FileType": "application/pdf",
            //        "ThumbImagePath": "http://localhost:4017/Content/images/pdf.png",
            //        "FileName": "Annual (1) (1).pdf",
            //        "DocSharedOrgs": [],
            //        "DocSharedOrgNames": ""
            //    };

            //    $scope.documentDetails = item;
            //    if (item.FileType != 'image/jpeg') {
            //        $scope.documentDetails.DocumentPath = $scope.documentDetails.ThumbImagePath;
            //    };
            //    //$('#upload-preview').modal('show');
            //    global.slideModalShow('#contractPreviewSlider', '.page-header', 'M');
            //};

            $scope.contractPreviewSliderCloseBtn = function () {
                global.slideModalShow('#contractPreviewSlider', '.page-header', 'M');
                $('#contractPreviewSlider.popupSlide').attr('size', '');
            }

            $scope.contractPreviewSliderCompExp = function () {
                global.slideModalMinMax('#contractPreviewSlider', '.page-header', 'M');
            }


            $scope.ContractUpload = function (contractId) {
                $scope.contractId = contractId;
                global.slideModalShow('#contractUploadSlider', '.page-header', 'S');
            };


            $scope.contractUploadSliderCloseBtn = function () {
                global.slideModalShow('#contractUploadSlider', '.page-header', 'S');
                //$('#contractUploadSlider.popupSlide').attr('size', '');
                $('#contractUploadSlider.popupSlide').removeAttr('size');

            }

            $scope.contractUploadSliderCompExp = function () {
                global.slideModalMinMax('#contractUploadSlider', '.page-header', 'S');
            }
            global.sliderResize();



        }]);

})(angular.module('PlayerModuleSPA'));
