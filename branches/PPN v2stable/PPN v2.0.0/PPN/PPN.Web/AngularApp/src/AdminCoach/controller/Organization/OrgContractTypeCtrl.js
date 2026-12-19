
(function (module) {

    module.controller('OrgContractTypeCtrl', ['$scope', 'API', '$upload', 'inform', 'blockUI', 'dialogService', 'FileService', '$http',
    function ($scope, API, $upload, inform, blockUI, dialogService, FileService, $http) {

        var _orgId = 0;
        if (localStorage._OrgId && localStorage._OrgId !== '0') {
            _orgId = localStorage._OrgId;
        }
        $scope._contractTypeList = [];
        $scope._newContractType = {};

        var commonBlock = blockUI.instances.get('commonBlockUI');
        var downloadBlockUI = blockUI.instances.get('downloadBlockUI');



        var initContractType = function () {
            $scope._newContractType = {
                ContractTypeId: 0,
                ContractName: '',
                OrgId: _orgId,
                Cost: 0,
                ContractFile: '',
                IsActive: true
            };
        };
        initContractType();

        var getContratTypeList = function () {
            API.get('/organization/getOrgContractType/' + _orgId + '/false').then(function (data) {
                if (data.Data) {
                    $scope._contractTypeList = data.Data;
                }
                else {
                    $scope._contractTypeList = [];
                }
            });
        };

        if (_orgId && _orgId !== '0') {
            getContratTypeList();
        };

        $scope.addContractType = function () {
            initContractType();
            $('#txtContractDoc').val('');
            global.slideModalShow('#contractTypeSlider', '.page-header', 'S');
        };

        //Document upload
        $scope.upload = [];

        var uploadProcess = function ($files) {
            commonBlock.start('Requesting..');
            for (var i = 0; i < $files.length; i++) {
                var $file = $files[i];
                $scope.file = $files[i];

                (function (index) {
                    $scope.upload[index] = $upload.upload({
                        url: apiURL + "/organization/SaveOrgContractTypeWithFile",
                        method: "POST",
                        data: { fileUploadObj: $scope._newContractType },
                        file: $file
                    }).progress(function (evt) {
                        // get upload percentage
                        //console.log('percent: ' + parseInt(100.0 * evt.loaded / evt.total));
                    }).success(function (data, status, headers, config) {
                        getContratTypeList();
                        initContractType();
                        inform.add("Request successful!!", { "type": "success", "ttl": 3000 });
                        global.slideModalShow('#contractTypeSlider', '.page-header', 'S');
                        commonBlock.stop();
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
        };

        $scope._saveContractType = function () {

            API.post('/organization/SaveOrgContractType', JSON.stringify($scope._newContractType)).then(function (data) {
                getContratTypeList();
                initContractType();
                global.slideModalShow('#contractTypeSlider', '.page-header', 'S');
            });
        };

        $scope.onFileSelect = function ($files) {

            $scope._saveContractType = function () {
                uploadProcess($files);
            };

            $scope.abortUpload = function (index) {
                $scope.upload[index].abort();
            }
        };

        $scope._editContractType = function (contractType) {
            $scope._newContractType = {
                ContractTypeId: contractType.ContractTypeId,
                ContractName: contractType.ContractName,
                OrgId: contractType.OrgId,
                Cost: contractType.Cost,
                ContractFile: '',
                IsActive: contractType.IsActive
            };
            $('#txtContractDoc').val('');
            global.slideModalShow('#contractTypeSlider', '.page-header', 'S');
        };

        var deleteContractTypeAPI = function (contractTypeId) {
            API.delete('/organization/DeleteSaveOrgContractType/' + contractTypeId).then(function (data) {
                getContratTypeList();
            });
        };

        $scope._deleteContractType = function (contractTypeId) {
            dialogService.showDialog('Delete confirmation', 'Do you want to delete this contract type?').then(function (res) {
                deleteContractTypeAPI(contractTypeId);
            }, function (res) { });

        };


        var downloadFile = function (url, filename) {
            downloadBlockUI.start('downloading....');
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
                    downloadBlockUI.stop();
                    window.open(baseURL, '_blank', '');

                }


            }).error(function (data, status) {
                console.log("Request failed with status: " + status);
                downloadBlockUI.stop();
            });
        }



        $scope.downloadContractFile = function (contract) {

            if (contract && contract.ContractTypeId && contract.ContractName) {


                // FileService.download("/organization/GetOrgContractTypeGetFile/" + contract.ContractTypeId, contract.ContractName + '.pdf');
                downloadFile("/organization/GetOrgContractTypeGetFile/" + contract.ContractTypeId, contract.ContractName + '.pdf');
            }
        }




        $scope.minMaxContractSlider = function () {
            global.slideModalMinMax('#contractTypeSlider', '.page-header', 'S');
        };

        $scope.closeContractSlider = function () {
            global.slideModalShow('#contractTypeSlider', '.page-header', 'S');
        };

    }]);

})(angular.module('AdminCoachModuleSPA'));