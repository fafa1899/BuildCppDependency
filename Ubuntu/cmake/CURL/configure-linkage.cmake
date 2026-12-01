# Keep the selected OpenSSL on downstream link lines when the system also
# supplies libraries with the same SONAMEs.
cmake_language(DEFER CALL target_link_libraries libcurl_shared INTERFACE OpenSSL::SSL OpenSSL::Crypto)
