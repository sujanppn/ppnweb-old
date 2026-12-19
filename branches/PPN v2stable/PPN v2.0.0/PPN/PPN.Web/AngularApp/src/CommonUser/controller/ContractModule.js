

(function (module) {

    module.service('ContractService', function ($http, $q, API) {

        //this.getContratTypeList = function () {
        //    var deferred = $q.defer();

        //    API.get('/organization/getOrgContractType/' + 2 + '/true' + '/' + 335,{ ShowLoader: true }).then(function (data) {
        //        deferred.resolve(data);
        //    });
        //    return deferred.promise;
        //};

    });

    module.controller("UserContractCtrl", ["$scope", "API", "$filter", "FileReaderJS", '$http', 'ContractService', function ($scope, API, $filter, FileReaderJS, $http, ContractService) {


        var _orgId = 0;
        if (localStorage._OrgId) {
            _orgId = localStorage._OrgId;
        }

        $scope.isAlreadySave = false;
        var _user = {}; // player's info
        $scope.userFullName = '';
        $scope.userAge = '';
        $scope.editMode = false;
        $scope.UserType = '';

        $scope._newContract = {};
        $scope.contractHistoryList = [];
        $scope.currentContractList = [];
        $scope.docHistoryList = [];
        $scope.lookup = {};
        $scope.isEditMode = false;
        var orgContractTypeIdInEditSetFirst = 0;

        var initSetDeafultValue = function () {
            $scope.isAlreadySave = false;
            $scope.isEditMode = false;
            $scope.editMode = false;
        };

        var initNewContract = function () {

            $scope._newContract = {
                OrgPlayerContractStatusId: 0,
                UserId: 0,
                ContractStatusId: 0,
                OrgContractTypeId: 0,
                EffectiveDate: moment().format('MM/DD/YYYY'),
                EffectiveToDate: moment().add(1, 'months').format('MM/DD/YYYY'),
                RenewalDate: moment().add(1, 'months').format('MM/DD/YYYY'),
                ContractPrice: 0,
                PaidAmount: 0,
                IsMonthlyPayment: false,
                SendContract: false,
                Note: '',
                ContractSignedDate: '',
                OrganizationId: _orgId,
                IsMembershipContract: false,
                ContractDocNote: ''
            };
        };
        initNewContract();
        $scope.defaultUserImage = profileImg = baseURL + "/Content/assets/images/ppn/user.jpg";
        $scope.UserProfileImage = '';
        $scope.$on('openPlayerContract', function (event, user) {

            _user = user;
            $scope.userFullName = user.FullName;

            try {
                var birthDate = moment.utc(user.BirthDate).format('MM/DD/YYYY');
                var age = $filter('age')(birthDate);
                $scope.userAge = "(" + age + " yrs)";
                $scope.UserProfileImage = user.UserImage;
                if (user.UserProfileImage) {
                    $scope.UserProfileImage = user.UserProfileImage;
                }

                if (_user.UserType) {
                    $scope.UserType = 'Player';

                } else {

                    $scope.UserType = 'Coach';
                }

            } catch (e) {
                console.log(e);
                $scope.userAge = '';
            }
            getContractHistoryList();
            getCurrentContractList();
            getContratTypeList();
            global.slideModalShow('#contractSlider', '.page-header', 'L', { "z-index": "10006" });
        });



        var getContractDoc = function (contractId) {
            API.get('/OrgPlayer/GetContractDocs/' + contractId).then(function (data) {
                if (data.Data) {
                    $scope.docHistoryList = data.Data;
                }
            });
        };


        var getContratTypeList = function () {
            API.get('/organization/getOrgContractType/' + _orgId + '/true' + '/' + _user.UserId).then(function (data) {

                if (data.Data) {
                    $scope.lookup.ContractTypeList = data.Data;
                }
                else {
                    $scope.lookup.ContractTypeList = [];
                }
            });
        };

        var getContractStatusLookup = function () {

            API.get('/CommonLookup/GetGeneralLookupJSON/CONTRACTSTATUS').then(function (data) {
                if (data && data.CONTRACTSTATUS) {
                    $scope.lookup.ContractStatusList = data.CONTRACTSTATUS;
                }
                else {
                    $scope.lookup.ContractStatusList = [];
                }
            });

        };
        getContractStatusLookup();



        var getCurrentContractList = function () {
            API.get('/orgplayer/GetOrgActiveContract?userId=' + _user.UserId + '&orgId=' + _orgId).then(function (data) {

                if (data.Data) {
                    $scope.currentContractList = data.Data;
                }
                else {
                    $scope.currentContractList = [];
                }
            });
        };

        var getContractHistoryList = function () {
            API.get('/orgplayer/GetOrgContractHistory?userId=' + _user.UserId + '&orgId=' + _orgId).then(function (data) {
                if (data.Data) {
                    $scope.contractHistoryList = data.Data;
                }
                else {
                    $scope.contractHistoryList = [];
                }
            });
        };

        $scope.onContractTypeChange = function (value) {

            if (value == null || value == '') {
                $scope.HasContractFile = false;

            }

            var cost = global.getMatchedPropertyByProperty($scope.lookup.ContractTypeList, 'ContractTypeId', value, 'Cost');

            $scope._newContract.ContractPrice = cost;

            var isContractTypeChangeInEditMode = false;
            if (value == orgContractTypeIdInEditSetFirst) {
                isContractTypeChangeInEditMode = false;
                $scope.isAlreadySave = false;
            } else {
                isContractTypeChangeInEditMode = true;
            }

            if (value) {
                angular.forEach($scope.lookup.ContractTypeList, function (item) {
                    if (item.ContractTypeId == value) {
                        if (!$scope.isEditMode || isContractTypeChangeInEditMode) {

                            $scope.isAlreadySave = item.AlreadyUsed;
                        }

                        if (item.HasContractFile === true) {
                            $scope.HasContractFile = item.HasContractFile;
                            $scope.fileData = item;
                            $scope.ViewFiles = "Contract File";
                        } else {
                            $scope.HasContractFile = false;
                            $scope.ViewFiles = 'No Contract File';
                        }
                    }
                });
            } else {
                $scope.fileData = {};
                $scope.ViewFiles = "";
            }
        };

        $scope.downloadContractFile = function (contract) {
            if (contract && contract.ContractTypeId && contract.ContractName) {
                downloadFileAndView("/organization/GetOrgContractTypeGetFile/" + contract.ContractTypeId, contract.ContractName + '.pdf');
            }
        }

        var downloadFileAndView = function (url, filename) {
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

                    var blob = new Blob([data], { type: 'application/pdf' });
                    var fileURL = URL.createObjectURL(blob);
                    window.open(fileURL);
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


            }).error(function (dataerror, status) {

                if (status == 404) {
                    alert('file not found !');
                }

            });
        }


        $scope._addNewContract = function () {
            initNewContract();
            getContratTypeList();
            $scope._newContract.UserId = _user.UserId;
            $scope.HasContractFile = false;
            $scope.ViewFiles = '';
            $scope.editMode = true;
            $scope.isEditMode = false;
        };

        $scope._editPlayerContract = function (contractId) {
            initNewContract();
            initSetDeafultValue();
            getContratTypeList();
            $scope._newContract.UserId = 0;
            $scope._newContract = global.getMatchedPropertyByProperty($scope.currentContractList, 'OrgPlayerContractStatusId', contractId, null);
            $scope._newContract.UserId = _user.UserId;
            $scope._newContract.ContractSignedDate = $scope._newContract.ContractSignedDate || '';
            $scope.editMode = true;
            $scope.isEditMode = true;
            getContractDoc(contractId);
            orgContractTypeIdInEditSetFirst = $scope._newContract.OrgContractTypeId;
            $scope.onContractTypeChange($scope._newContract.OrgContractTypeId);
        }

        $scope._cancel = function () {
            $scope.editMode = false;
            initNewContract();
        };

        $scope._saveContract = function () {
            var contractObj = {
                OrgPlayerContractStatusId: $scope._newContract.OrgPlayerContractStatusId,
                UserId: $scope._newContract.UserId,
                ContractStatusId: $scope._newContract.ContractStatusId,
                EffectiveDate: $scope._newContract.EffectiveDate,
                EffectiveToDate: $scope._newContract.EffectiveToDate,
                RenewalDate: $scope._newContract.RenewalDate,
                ContractPrice: $scope._newContract.ContractPrice,
                OrgContractTypeId: $scope._newContract.OrgContractTypeId,
                PaidAmount: $scope._newContract.PaidAmount,
                IsMonthlyPayment: $scope._newContract.IsMonthlyPayment,
                IsMembershipContract: $scope._newContract.IsMembershipContract,
                SendContract: $scope._newContract.SendContract,
                Note: $scope._newContract.Note,
                ContractSignedDate: $scope._newContract.ContractSignedDate || null,
                OrganizationId: _orgId,
                ContractDocNote: $scope._newContract.ContractDocNote
            };

            if ($scope._newContract.SendContract) {
                if (!$scope.HasContractFile) {
                    alert('This contract has no file attached,please attached file first !');
                    return;
                }
            }

            if ($scope.isAlreadySave) {
                if (confirm('Do you want to replace the current contract ?')) {

                    API.post('/orgplayer/UpdatePlayerContract', JSON.stringify(contractObj)).then(function (data) {
                        $scope.editMode = false;
                        initNewContract();
                        getCurrentContractList();
                        getContractHistoryList();
                        $scope.$emit('reloadGridAfterContractUpdate');
                    });
                }
            } else {

                API.post('/orgplayer/UpdatePlayerContract', JSON.stringify(contractObj)).then(function (data) {
                    $scope.editMode = false;
                    initNewContract();
                    getCurrentContractList();
                    getContractHistoryList();
                    $scope.$emit('reloadGridAfterContractUpdate');
                })
            }

        };

        $scope.viewDocHistoryFileInEditView = function (code) {

            if (code) {
                downloadFileAndView("/OrgPlayer/DownloadUserContract/" + code);
            }

        };

        var getContractDocList = function (contractId) {

            API.get('/OrgPlayer/GetContractDocs/' + contractId).then(function (data) {

                if (data.Data) {

                    $scope.contractHistoryDocList = data.Data;
                }
            });

        };



        $scope.goToContractDocListSilder = function (contractId) {

            getContractDocList(contractId);
            global.slideModalShow('#historyContractDocListSlider', '.page-header', 'M');
        };

        $scope._deleteContract = function (contractId) {

            if (confirm('Do you really want to delete ?')) {

                API.post('/orgplayer/DelUserContract', contractId).then(function (data) {

                    getContractHistoryList();
                    getCurrentContractList();
                });

            }


        };

        $scope.viewdocFileSendByCoach = function (docCode) {

            if (docCode) {
                downloadFileAndView("/OrgPlayer/DownloadUserContract/" + docCode);
            }
        };

        $scope.viewdocFileSendByPlayer = function (docCode) {
            if (docCode) {
                downloadFileAndView("/OrgPlayer/DownloadUserSignedContract/" + docCode);
            }
        }


        $scope.historyContractDocListSliderCloseBtn = function (e) {
            global.slideModalShow('#historyContractDocListSlider', '.page-header', 'M');
            $('#historyContractDocListSlider.popupSlide').removeAttr('size');
        };
        $scope.historyContractDocListSliderCompExp = function () {

            global.slideModalMinMax('#historyContractDocListSlider', '.page-header', 'M');
        };

        $scope.contractSliderCloseBtn = function (e) {
            global.slideModalShow('#contractSlider', '.page-header', 'L');
            initNewContract();
            $scope.editMode = false;
        };



        $scope.contractSliderCompExp = function () {
            global.slideModalMinMax('#contractSlider', '.page-header', 'L');
        };

        global.sliderResize();


    }]);

    module.controller("UserOwnContractCtrl", ['$scope', 'API', '$upload', '$http', 'inform', 'blockUI', 'FileService', 'localStorageService', function ($scope, API, $upload, $http, inform, blockUI, FileService, localStorageService) {

        $scope.ContractDocument = {
            ContractId: 0,
            Notes: '',
            DocName: ''
        };
        $scope.ListOfUserContract = [];
        $scope.listHistoryUserContract = [];
        $scope.contractId = 0;

        var commonBlock = blockUI.instances.get('commonBlockUI');

        var _cleanContractDocumentForm = function () {

            $scope.ContractDocument.DocName = '';
            $scope.message = '';
        };

        // if parent 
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
        // end if parent

        var getUserContractList = function () {

            var url = "/OrgPlayer/GetMyActiveContract";
            if (_isParent)
                url = "/OrgPlayer/GetMyActiveContract?UserId=" + _selectedChildUserId;
            API.get(url).then(function (data) {
                if (data.Data) {
                    $scope.ListOfUserContract = data.Data;
                }
            });
        };

        getUserContractList();
        $scope.upload = [];

        $scope.onFileSelect = function ($files) {

            $scope.saveContactDocument = function () {

                commonBlock.start('Requesting...');

                for (var i = 0; i < $files.length; i++) {
                    var $file = $files[i];
                    $scope.file = $files[i];
                    $scope.ContractDocument.ContractId = $scope.contractId;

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
                            getUserContractList();
                            _cleanContractDocumentForm();
                            global.slideModalShow('#contractUploadSlider', '.page-header', 'S');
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

        var getHistoryUserContract = function () {
            var url = "/OrgPlayer/GetMyContractHistory";
            if (_isParent)
                url = "/OrgPlayer/GetMyContractHistory?UserId=" + _selectedChildUserId;
            API.get(url).then(function (data) {
                if (data.Data) {
                    $scope.listHistoryUserContract = data.Data;
                }
            });

        }; getHistoryUserContract();

        $scope.userSignedContractDoc = function (docCode) {
            if (docCode) {
                FileService.download("/OrgPlayer/DownloadUserSignedContract/" + docCode, docCode + '.pdf');
            }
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

})(angular.module('ContractModule', []));