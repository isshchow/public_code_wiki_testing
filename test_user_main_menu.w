&ANALYZE-SUSPEND _VERSION-NUMBER WDT_v2r1 Web-Object
&ANALYZE-RESUME
&ANALYZE-SUSPEND _CODE-BLOCK _CUSTOM Definitions

/* Parameters Definitions ---      */

/* Local Variable Definitions ---       */
DEF VAR l_title        	        AS CHAR INIT ""     NO-UNDO.
DEF VAR l_unexp_err  		  AS LOG  INIT TRUE   NO-UNDO.
DEF VAR l_out_err    		  AS LOG  INIT FALSE  NO-UNDO.
DEF VAR l_err_type              AS CHAR INIT ""     NO-UNDO.
DEF VAR l_err_str    		  AS CHAR INIT ""     NO-UNDO.
DEF VAR l_header_tag_out  	  AS LOG  INIT FALSE  NO-UNDO.

DEF VAR l_func_hdr              AS CHAR INIT ""     NO-UNDO.
DEF VAR l_admin_grp_email 	  AS CHAR INIT ''    NO-UNDO.

&ANALYZE-RESUME
&ANALYZE-SUSPEND _PREPROCESSOR-BLOCK

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE Web-Object


&ANALYZE-RESUME


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Other Settings: COMPILE
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

&ANALYZE-SUSPEND _INCLUDED-LIBRARIES
/* Included Libraries --- */
{src/web/method/wrap-cgi.i}
{odbc_common.i}              /* for creating current timestamp for Rdb table */
{test_global_var.i}            /* common global variables */
{test_genr_util.i}             /* common webspeed validation/formatting utility */
{test_appl_util.i}             /* application utility */
{test_page_flow_handle.i}      /* page flow handling */

&ANALYZE-RESUME _END-INCLUDED-LIBRARIES


&ANALYZE-SUSPEND _CODE-BLOCK _CUSTOM "Main Code Block"

/* ************************  Main Code Block  *********************** */

/* The CLOSE event can be used from inside or outside the procedure to  */
/* terminate it.                                                        */
ON CLOSE OF THIS-PROCEDURE
   RUN dispatch ('destroy':U).

/* Process the latest WEB event. */
RUN process-web-request.

/* Run the local/adm-destroy procedures, if the procedure is ending.    */
IF NOT THIS-PROCEDURE:PERSISTENT THEN RUN dispatch ('destroy':U).
&ANALYZE-RESUME
/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _CODE-BLOCK _PROCEDURE output-header
PROCEDURE output-header :

  output-content-type ("text/html":U).

END PROCEDURE.
&ANALYZE-RESUME


&ANALYZE-SUSPEND _CODE-BLOCK _PROCEDURE process-web-request
PROCEDURE process-web-request :
/*------------------------------------------------------------------------------
  Purpose:     Process the web request.
  Parameters:  <none>
  Notes:
------------------------------------------------------------------------------*/

  /*
   * Output the MIME header and set up the object as state-less or state-aware.
   * This is required if any HTML is to be returned to the browser.
   */

RUN page_init.
RUN output-header.

l_title = "{&G_SYSTEM_TT_NAME}".
l_func_hdr = "{&G_ADMIN_MAIN_HDR_FUNC_ID}".

l_unexp_err = true.
main_blk:
do transaction on error undo main_blk, leave main_blk
               on stop  undo main_blk, leave main_blk:

  find first test_ADMIN_GRP_TAB where test_ADMIN_GRP_TAB.admin_grp_cde = "{&G_ARR_SNAME}" no-lock no-error no-wait.
  if available(test_ADMIN_GRP_TAB) then
  do:
    l_admin_grp_email = trim(init_null_string(test_ADMIN_GRP_TAB.admin_grp_email)).
    if index(l_admin_grp_email, "@") = 0 then
      l_admin_grp_email = l_admin_grp_email + "{&G_EMAIL_DOMAIN}".
  end.


{&OUT} '<html>~n'.
{&OUT} '<head>~n'.
{&OUT} '<META HTTP-EQUIV="Content-type" CONTENT="text/html~; charset=UTF-8">~n'.
{&OUT} '<title>{&G_BROWSER_TT_NAME}</title>~n'.
{&OUT} '<LINK REL=STYLESHEET HREF={&G_test_STYLE} TYPE="text/css">~n'.
{&OUT} '<script language="JavaScript" SRC={&G_DF_JS_FUNC}></script>~n'.
{&OUT} '<script language="JavaScript"><!--~n'.

{&OUT} 'function link_page(js_func_hdr, js_func_cde, js_func_page, js_func_title) ~{~n'.
{&OUT} '  var js_url = "{&G_3f_FUNC_ID}.r"~;~n'.
{&OUT} '      js_url = js_url + "?f_func_hdr=" + js_func_hdr~;~n'.
{&OUT} '      js_url = js_url + "&f_func_cde=" + js_func_cde~;~n'.
{&OUT} '      js_url = js_url + "&f_func_page=" + js_func_page~;~n'.
{&OUT} '      js_url = js_url + "&f_func_title=" + escapeStr(js_func_title)~;~n'.
{&OUT} '  top.window.location = js_url~;~n'.
{&OUT} '~}~n'.

{&OUT} '// --></script>~n'.

{&OUT} '<STYLE>~n'.
{&OUT} '  .PAGE-BG      ~{background-color:#F2F9FD~}~n'.  /* light blue */
{&OUT} '  .MENU-BORDER  ~{background-color:#CDCDCD~}~n'.  /* grey */
{&OUT} '  .MENU-BG      ~{background-color:#F1F0ED~}~n'.  /* light grey */
{&OUT} '  .TITLE        ~{font-size:12pt~; font-weight:bold~; color:#6666FF~}~n'.  /* blue */
{&OUT} '</STYLE>~n'.
{&OUT} '</head>~n'.

  l_header_tag_out = true.

{&OUT} '<body class="PAGE-BG">~n'.
{&OUT} '<table width={&G_PAGE_TAB_WIDTH} border="0" cellpadding="0" cellspacing="0">~n'.
{&OUT} '  <tr>~n'.
{&OUT} '    <td colspan="2">&nbsp~;</td>~n'.
{&OUT} '  </tr>~n'.
{&OUT} '  <tr>~n'.
{&OUT} '    <td width="20" nowrap>&nbsp~;</td>~n'.
{&OUT} '    <td align="center">~n'.

{&OUT} '      <table class="MENU-BORDER" width="100%" border="0" cellspacing="0" cellpadding="1">~n'.
{&OUT} '        <tr>~n'.
{&OUT} '          <td>~n'.

{&OUT} '            <table class="MENU-BG" width="100%" border="0" cellspacing="0" cellpadding="5" align="center">~n'.
{&OUT} '              <tr>~n'.
{&OUT} '                <td colspan="4"><img src="{&G_BLANK_IMG}" width="1" height="2"></td>~n'.
{&OUT} '              </tr>~n'.
{&OUT} '              <tr>~n'.
{&OUT} '                <td width="1%">&nbsp~;</td>~n'.
{&OUT} '                <td class="TITLE" colspan="2" align="center">Welcome to the {&G_SYSTEM_TT_NAME}</td>~n'.
{&OUT} '                <td width="1%">&nbsp~;</td>~n'.
{&OUT} '              </tr>~n'.
{&OUT} '              <tr>~n'.
{&OUT} '                <td colspan="4"><img src="{&G_BLANK_IMG}" width="1" height="2"></td>~n'.
{&OUT} '              </tr>~n'.
{&OUT} '              <tr>~n'.
{&OUT} '                <td width="1%">&nbsp~;</td>~n'.
{&OUT} '                <td colspan="2">Please note that :</td>~n'.
{&OUT} '                <td width="1%">&nbsp~;</td>~n'.
{&OUT} '              </tr>~n'.
{&OUT} '              <tr>~n'.
{&OUT} '                <td width="1%">&nbsp~;</td>~n'.
{&OUT} '                <td width="5%" align="right" valign="top"><img src="{&G_BLUE_DOT}" border="0"></td>~n'.
{&OUT} '                <td width="93%" valign="top">~n'.

  if l_admin_grp_email = "" then
{&OUT} '                  For enquiries or assistance, please contact {&G_ARR_SNAME}.~n'.
  else
{&OUT} '                  For enquiries or assistance, please contact {&G_ARRO_SNAME} at <a href="mailto:' l_admin_grp_email '">' l_admin_grp_email '</a>.~n'.

{&OUT} '                </td>~n'.
{&OUT} '                <td width="1%">&nbsp~;</td>~n'.
{&OUT} '              </tr>~n'.
{&OUT} '              <tr>~n'.
{&OUT} '                <td width="1%">&nbsp~;</td>~n'.
{&OUT} '                <td width="5%" align="right" valign="top"><img src="{&G_BLUE_DOT}" border="0"></td>~n'.
{&OUT} '                <td width="93%" valign="top">This system is available daily from 08:00 to 23:00 (Hong Kong Time).</td>~n'.
{&OUT} '                <td width="1%">&nbsp~;</td>~n'.
{&OUT} '              </tr>~n'.
{&OUT} '              <tr>~n'.
{&OUT} '                <td width="1%">&nbsp~;</td>~n'.
{&OUT} '                <td colspan="2">&nbsp~;</td>~n'.
{&OUT} '                <td width="1%">&nbsp~;</td>~n'.
{&OUT} '              </tr>~n'.
{&OUT} '              <tr>~n'.
{&OUT} '                <td width="1%">&nbsp~;</td>~n'.
{&OUT} '                <td colspan="2">&nbsp~;</td>~n'.
{&OUT} '                <td width="1%">&nbsp~;</td>~n'.
{&OUT} '              </tr>~n'.
{&OUT} '              <tr>~n'.
{&OUT} '                <td width="1%">&nbsp~;</td>~n'.
{&OUT} '                <td colspan="2">&nbsp~;</td>~n'.
{&OUT} '                <td width="1%">&nbsp~;</td>~n'.
{&OUT} '              </tr>~n'.
{&OUT} '              <tr>~n'.
{&OUT} '                <td width="1%">&nbsp~;</td>~n'.
{&OUT} '                <td colspan="2">&nbsp~;</td>~n'.
{&OUT} '                <td width="1%">&nbsp~;</td>~n'.
{&OUT} '              </tr>~n'.
{&OUT} '              <tr>~n'.
{&OUT} '                <td width="1%">&nbsp~;</td>~n'.
{&OUT} '                <td colspan="2">Please choose one of the following action :</td>~n'.
{&OUT} '                <td width="1%">&nbsp~;</td>~n'.
{&OUT} '              </tr>~n'.
{&OUT} '              <tr>~n'.
{&OUT} '                <td width="1%">&nbsp~;</td>~n'.
{&OUT} '                <td width="5%" valign="top">&nbsp~;</td>~n'.
{&OUT} '                <td width="93%" valign="top">~n'.
/*anna - for later implementation
{&OUT} '                  [~n'.
{&OUT} '                  <a href="javascript: link_page(''{&G_USER_FUNC_HDR_FUNC_ID}'', ''UB01'', ''{&G_VENUE_AVAIL_ENQ_SEL_FUNC_ID}'', ''{&G_VENUE_AVAIL_ENQ_TT_NAME}'')" onMouseOver="window.status=''{&G_USER_VENUE_ENQ_LINK}'';return true;" onMouseOut="window.status=''''">{&G_USER_VENUE_ENQ_LINK}</a> |~n'.
{&OUT} '                  <a href="javascript: link_page(''{&G_USER_FUNC_HDR_FUNC_ID}'', ''UB02'', ''{&G_BOOKG_NEW_VENUE_SEL_FUNC_ID}'', ''{&G_BOOKG_NEW_TT_NAME}'')" onMouseOver="window.status=''{&G_USER_BOOKG_NEW_LINK}'';return true;" onMouseOut="window.status=''''">{&G_USER_BOOKG_NEW_LINK}</a> |~n'.
{&OUT} '                  <a href="javascript: link_page(''{&G_USER_FUNC_HDR_FUNC_ID}'', ''UB03'', ''{&G_BOOKG_SEL_FUNC_ID}'', ''{&G_BOOKG_MOD_TT_NAME}'')" onMouseOver="window.status=''{&G_USER_BOOKG_MOD_LINK}'';return true;" onMouseOut="window.status=''''">{&G_USER_BOOKG_MOD_LINK}</a> |~n'.
{&OUT} '                  <a href="javascript: link_page(''{&G_USER_FUNC_HDR_FUNC_ID}'', ''UB04'', ''{&G_BOOKG_SEL_FUNC_ID}'', ''{&G_BOOKG_CANCL_TT_NAME}'')" onMouseOver="window.status=''{&G_USER_BOOKG_CANCL_LINK}'';return true;" onMouseOut="window.status=''''">{&G_USER_BOOKG_CANCL_LINK}</a> |~n'.
{&OUT} '                  <a href="javascript: link_page(''{&G_USER_FUNC_HDR_FUNC_ID}'', ''UB05'', ''{&G_BOOKG_ENDR_SEL_FUNC_ID}'', ''{&G_BOOKG_ENDR_TT_NAME}'')" onMouseOver="window.status=''{&G_USER_BOOKG_ENDR_LINK}'';return true;" onMouseOut="window.status=''''">{&G_USER_BOOKG_ENDR_LINK}</a> |~n'.
{&OUT} '                  <a href="javascript: link_page(''{&G_USER_FUNC_HDR_FUNC_ID}'', ''UB06'', ''{&G_BOOKG_MOD_DECI_SEL_FUNC_ID}'', ''{&G_BOOKG_MOD_DECI_TT_NAME}'')" onMouseOver="window.status=''{&G_USER_BOOKG_MOD_DECI_LINK}'';return true;" onMouseOut="window.status=''''">{&G_USER_BOOKG_MOD_DECI_LINK}</a> |~n'.
{&OUT} '                  <a href="javascript: link_page(''{&G_USER_FUNC_HDR_FUNC_ID}'', ''UB07'', ''{&G_BOOKG_ENQ_SEL_FUNC_ID}'', ''{&G_BOOKG_ENQ_TT_NAME}'')" onMouseOver="window.status=''{&G_USER_BOOKG_ENQ_LINK}'';return true;" onMouseOut="window.status=''''">{&G_USER_BOOKG_ENQ_LINK}</a> |~n'.
{&OUT} '                  <a href="javascript: link_page(''{&G_USER_FUNC_HDR_FUNC_ID}'', ''UB08'', ''{&G_BOOKG_BR_ENQ_SEL_FUNC_ID}'', ''{&G_BOOKG_BR_TT_NAME}'')" onMouseOver="window.status=''{&G_USER_BOOKG_BR_LINK}'';return true;" onMouseOut="window.status=''''">{&G_USER_BOOKG_BR_LINK}</a>~n'.
{&OUT} '                  ]~n'.
anna*/
/*anna - current implementation */
{&OUT} '                  [~n'.
{&OUT} '                  <a href="javascript: link_page(''{&G_USER_FUNC_HDR_FUNC_ID}'', ''UB21'', ''{&G_BOOKG_CONTACT_FUNC_ID}'', ''{&G_REQUEST_NEW_TT_NAME}'')" onMouseOver="window.status=''{&G_USER_REQUEST_NEW_LINK}'';return true;" onMouseOut="window.status=''''">{&G_USER_REQUEST_NEW_LINK}</a> |~n'.
{&OUT} '                  <a href="javascript: link_page(''{&G_USER_FUNC_HDR_FUNC_ID}'', ''UB22'', ''{&G_USER_REQUEST_SEL_FUNC_ID}'', ''{&G_REQUEST_MOD_TT_NAME}'')" onMouseOver="window.status=''{&G_USER_REQUEST_MOD_LINK}'';return true;" onMouseOut="window.status=''''">{&G_USER_REQUEST_MOD_LINK}</a> |~n'.
{&OUT} '                  <a href="javascript: link_page(''{&G_USER_FUNC_HDR_FUNC_ID}'', ''UB23'', ''{&G_USER_REQUEST_SEL_FUNC_ID}'', ''{&G_REQUEST_CANCL_TT_NAME}'')" onMouseOver="window.status=''{&G_USER_REQUEST_CANCL_LINK}'';return true;" onMouseOut="window.status=''''">{&G_USER_REQUEST_CANCL_LINK}</a>~n'.
{&OUT} '                  ]~n'.
{&OUT} '                </td>~n'.
{&OUT} '                <td width="1%">&nbsp~;</td>~n'.
{&OUT} '              </tr>~n'.
{&OUT} '              <tr>~n'.
{&OUT} '                <td colspan="4"><img src="{&G_BLANK_IMG}" width="1" height="2"></td>~n'.
{&OUT} '              </tr>~n'.
{&OUT} '            </table>~n'.

{&OUT} '          </td>~n'.
{&OUT} '        </tr>~n'.
{&OUT} '      </table>~n'.

{&OUT} '    </td>~n'.
{&OUT} '  </tr>~n'.
{&OUT} '</table>~n'.

  l_unexp_err = false.
end.  /* main_blk */


if l_unexp_err then
do:
  if l_err_str = "" then
    l_err_str = "{&G_FATAL_ERROR_IND}|RBS0001".

  l_err_type = substring(l_err_str, 1, 1).
  l_err_str  = substring(l_err_str, 3, (length(l_err_str) - 2)).

  case l_err_type:
    when "{&G_FATAL_ERROR_IND}" then  /* Fatal Error */
      make_url_page_fatal_sync(l_func_hdr, l_title, l_err_str, l_header_tag_out).
  end.  /* case l_err_type */
  
  leave.
end.

{&OUT} '</body>~n'.
{&OUT} '</html>~n'.

END PROCEDURE.
&ANALYZE-RESUME


