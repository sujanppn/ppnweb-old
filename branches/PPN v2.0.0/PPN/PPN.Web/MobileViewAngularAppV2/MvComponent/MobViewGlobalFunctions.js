/************Global functions (dependencies : jQuery)*************/

function userTimezoneOffsetValue() {
    var arr = [];
    for (var i = 1; i <= 12; i++) {
        var d = new Date();
        // d.setDate(i);
        d.setMonth(i);
        newoffset = d.getTimezoneOffset();
        arr.push(newoffset);
    }
    //DST = Math.min.apply(null, arr);
    nonDST = Math.max.apply(null, arr);
    return (nonDST * (-1));
};

window.localStorage = window.localStorage || {};

window.global = {

    userTimezoneOffset: (new Date().getTimezoneOffset() * (-1)),
    userTimezoneOffsetMobile: function () {

        return (new Date().getTimezoneOffset() * (-1));
    },

    userTimezoneOffsetV2: (userTimezoneOffsetValue()),

    mvrequestRefreshToken: true,

    parseError: function (o) {
        var err = [];
        for (var key in o.ModelState) {
            for (var i = 0; i < o.ModelState[key].length; i++) {
                err.push(o.ModelState[key][i]);
            }
        }
        return err;
    },

    getMatchedListByProperty: function (arr, arrProp, matchValue) {
        var objList = $.grep(arr, function (o) { return o[arrProp] == matchValue; });
        if (objList != null && objList.length > 0) {
            return objList;
        } else { return null; }
    },

    mvapiSuccessHandler: function (data, status, verb, inform, config, uri) {
        config = config || {};

        //conditional hide msg rule for MsgCode cases
        if (config.HideSuccessMsgForMsgCodes && data.MsgCode && config.HideSuccessMsgForMsgCodes.indexOf(data.MsgCode) > -1) {
            config.ShowSuccessMessage = false;
        }

        if (inform.messages().length > 1) {
            inform.clear();
        }

        if (verb === 'post' && uri.indexOf('MarkInvitationAsRead') < 0) {
            if (data.WarningMessage) {
                var html = '';
                for (var i = 0; i < data.WarningMessage.length; i++) {
                    html += data.WarningMessage[i] + '<br/><br/>';
                }

                if (config.ShowSuccessMessage) {
                    inform.add(html, { "type": "warning", "ttl": 0, "html": true });
                    //$('#dangerTextId').text('');
                    //$("p").html(html);
                    //$("#danger-alert").alert();
                    //$("#danger-alert").fadeTo(2000, 500).slideUp(500, function () {
                    //    $("#danger-alert").slideUp(500);
                    //});
                }
            }
            else {
                if (config.ShowSuccessMessage) {
                    inform.add(config.DefaultSuccessMessage, { "type": "success", "ttl": 3000 });
                    $("#alertMszId").css("display", "block");
                    $('#msgTextId').text('');
                    $('#msgTextId').text(config.DefaultSuccessMessage);
                    $("#success-alert").alert();
                    $("#success-alert").fadeTo(2000, 500).slideUp(500, function () {
                        $("#success-alert").slideUp(500);
                    });                    
                }
            }
        }
        else if (verb === 'delete') {
            if (config.ShowSuccessMessage) {
                inform.add(config.DefaultSuccessMessage, { "type": "success", "ttl": 3000 });
            }
        }
    },

    mvapiErrorHandler: function (data, status, inform) {
        if (status === 401) {
            //$.get(apiURL + '/Values/GetCurrentDate').success(function (res) {

            //    if (moment(res) > moment(localStorage._TokenExpires)) {
            //        if (global.mvrequestRefreshToken) {
            //            global.mvrequestRefreshToken = false;
            //            global.mvrenewToken();
            //        }
            //    }
            //    else {
            //        //Redirect to Unauthorized page OR post unauthorized message
            //        inform.add('Unauthorized (401): Access denied.', { "type": "danger", "ttl": 3000 });
            //    }

            //    global.errorMessageShowTypeDanger('Unauthorized (401): Access denied.');
            //});
            global.errorMessageShowTypeDanger('Unauthorized (401): Access denied.');
        }
        else if (status === 400) {
            if (typeof data === 'object' && data['IsError'] === true) {

                var html = '';
                for (var i = 0; i < data['Message'].length; i++) {
                    html += data['Message'][i].Value + '<br/>';
                }
                inform.add(html, { "type": "danger", "ttl": 0, "html": true });
                global.errorMessageShowTypeDanger(html);
            }
            else if (typeof data === 'object' && data['Error'] === true) {

                inform.add(data['Message'], { "type": "danger", "ttl": 0, "html": true });
                global.errorMessageShowTypeDanger(data['Message']);
            }
            else {

                var error = global.parseError(data);
                var html = '';
                for (var i = 0; i < error.length; i++) {
                    html += error[i] + '<br>';
                }
                if (html === '') {
                    html = 'Error (400): An error have occurred. Please try again later.';
                }
                inform.add(html, { "type": "danger", "ttl": 0, "html": true });
                global.errorMessageShowTypeDanger(html);
            }
        }
        else if (status === 500) {
            inform.add('Network error (' + status + '): ' + data.Message, { "type": "danger", "ttl": 0 });
        }
    },

    replaceNullOrUndefined: function (model, replaceBy) {
        if (model === undefined || model === null) {
            model = replaceBy;
        }
        return model;
    },
    getMatchedIndexByObject: function (arr, arrProp, matchValue) {
        var index = -1;
        for (var i = 0; i < arr.length; i++) {
            if (arr[i][arrProp] == matchValue) {
                index = i;
                break;
            }
        }
        return index;
    },

    //mvrenewToken: function () {
    //    var params = 'grant_type=refresh_token&client_id=&refresh_token=' + localStorage._RefreshToken;

    //    $.post(tokenURL, params)
    //    .success(function (data) {
    //        localStorage._Token = data.access_token;
    //        localStorage._RefreshToken = data.refresh_token;
    //        localStorage._TokenExpiresIn = data['expires_in'];
    //        localStorage._TokenIssued = data['.issued'];
    //        localStorage._TokenExpires = data['.expires'];

    //        setTimeout(function () {
    //            location.reload();
    //        }, 500);

    //    })
    //    .error(function (data) {
    //        // temporary code to log token issue
    //        try {
    //            if (localStorage['_ProfilePhoto']) { localStorage.removeItem('_ProfilePhoto'); }
    //            if (localStorage['_Roles']) { localStorage.removeItem('_Roles'); }
    //            if (localStorage['_ProfileImage']) { localStorage.removeItem('_ProfileImage'); }
    //            if (localStorage['_OrgLogo']) { localStorage.removeItem('_OrgLogo'); }
    //            if (localStorage['_PlayerSports']) { localStorage.removeItem('_PlayerSports'); }
    //        } catch (e) {

    //        }

    //        var errMsg = "URL:" + params + " |||| " + JSON.stringify(localStorage) + " |||| " + JSON.stringify(data);
    //        global.logErrorsToBackend(errMsg);

    //        global.clearLocalStorage();
    //        if (location.pathname == '/account/' || location.pathname == 'Web/Home' || location.pathname == '/' || location.pathname == '') {
    //            location.reload();
    //        }
    //        else {
    //            location.assign(baseURL + '/account/#/login');
    //        }
    //    });
    //},

    removeSpecialCharsFromNumber: function (input) {
        try {
            var specialChars = ['-', '_', '.', '(', ')', '+'];
            for (var i = 0; i < specialChars.length; i++) {
                input = input.split(specialChars[i]).join('');
            }
        } catch (e) {

        }
        return input;
    },

      getMatchedPropertyByProperty: function (arr, arrProp, matchValue, retProp) {
        try {
            var obj = $.grep(arr, function (o) { return o[arrProp] == matchValue; });
            if (obj != null && obj.length > 0) {
                if (retProp !== undefined && retProp !== null) { return obj[0][retProp]; }
                else { return obj[0]; }
            } else { return null; }
        } catch (e) {
            //console.log(e);
            //console.log(arguments.callee.caller);
            return null;
        }
    },

    getMatchedPropertyById: function (arr, id, prop) {

        var obj = $.grep(arr, function (o) { return o.Id == id; });

        if (obj != null && obj.length > 0) {
            if (prop !== null && prop !== undefined) { return obj[0][prop]; }
            else { return obj[0]; }
        } else { return null; }
    },

    addItemIsCheckedAndReturnList: function (arry) {
        if (arry && arry.length > 0) {
            for (var i = 0; i < arry.length; i++) {
                arry[i].IsChecked = false;
            }
        }
        return arry;
    },
    errorMessageShowTypeDanger: function (html) {
        
        $("#alertMszId").css("display", "block");
        $('#dangerTextId').html('');
        $("#dangerTextId").html(html);
        $("#danger-alert").alert();
        $("#danger-alert").fadeTo(2000, 500).slideUp(500, function () {
            $("#danger-alert").slideUp(3000);
        });
    },

    isEmpty: function (obj) {

        // null and undefined are "empty"
        if (obj == null) return true;

        // Assume if it has a length property with a non-zero value
        // that that property is correct.
        if (obj.length > 0) return false;
        if (obj.length === 0) return true;

        // If it isn't an object at this point
        // it is empty, but it can't be anything *but* empty
        // Is it empty?  Depends on your application.
        if (typeof obj !== "object") return true;

        // Otherwise, does it have any properties of its own?
        // Note that this doesn't handle
        // toString and valueOf enumeration bugs in IE < 9
        for (var key in obj) {
            if (hasOwnProperty.call(obj, key)) return false;
        }

        return true;
    },

    functiontofindIndexByKeyValue: function (arraytosearch, key, valuetosearch)
    {
        for (var i = 0; i < arraytosearch.length; i++) {

            if (arraytosearch[i][key] == valuetosearch) {
                return i;
            }
        }
        return null;
    }


};

